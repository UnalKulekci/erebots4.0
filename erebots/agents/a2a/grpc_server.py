"""A2A over gRPC: a second door to the conversion agent, guarded like the HTTP one.

The server runs next to uvicorn on its own port (``settings.a2a_grpc_port``,
0 = off) and calls the same request handler as ``/a2a/conversion``. Every call
must carry the same Keycloak service token the HTTP route asks for.
"""

from __future__ import annotations

import grpc
from a2a.server.request_handlers import GrpcHandler, RequestHandler
from a2a.types import a2a_pb2_grpc

from erebots.config import settings
from erebots.security.keycloak import KeycloakError, decode_token


def _deny(code: grpc.StatusCode, message: str) -> grpc.RpcMethodHandler:
    """Return a method handler that only rejects the call with ``code`` and ``message``.

    An interceptor cannot abort a call itself: it has no ``context`` yet. It
    returns this handler instead of the real one, so the RPC never reaches the
    agent. It works for streaming RPCs too, because it aborts before anything
    is read.
    """

    async def abort(request, context):
        # https://grpc.github.io/grpc/python/_modules/grpc/aio/_base_server.html#ServicerContext
        await context.abort(code, message)

    return grpc.unary_unary_rpc_method_handler(abort)

# Inspered by https://github.com/grpc/grpc/blob/master/examples/python/auth/token_based_auth_server.py:36-52
class ServiceTokenInterceptor(grpc.aio.ServerInterceptor):
    """Let a call in only with a valid internal service token.

    The gRPC twin of the internal branch of ``auth_dispatch``: a missing or
    invalid bearer gives UNAUTHENTICATED (HTTP 401), a token from another
    client (``azp`` is not ``settings.internal_client_id``) gives
    PERMISSION_DENIED (HTTP 403). Nothing is checked when
    ``settings.enable_auth`` is off.
    """

    async def intercept_service(self, continuation, handler_call_details : grpc.HandlerCallDetails):

        # Same checks as erebots/api/auth_middleware.py, mapped line by line.
        # auth_middleware.py:83-84
        if not settings.enable_auth:
            return await continuation(handler_call_details)

        # auth_middleware.py:105 (HTTP has a headers dict, gRPC gives (key, value) pairs)
        auth_header = ""
        for key,value in handler_call_details.invocation_metadata or ():
            if key == "authorization":
                auth_header = value
                break
        # auth_middleware.py:106-110 (401 → UNAUTHENTICATED)
        if not auth_header.lower().startswith("bearer "):
            return _deny(grpc.StatusCode.UNAUTHENTICATED, "Missing bearer token")

        # auth_middleware.py:111
        bearer = auth_header.split(" ", 1)[1].strip()
        # auth_middleware.py:112-118 (401 → UNAUTHENTICATED)
        try:
            payload = await decode_token(bearer)
        except KeycloakError:
            return _deny(grpc.StatusCode.UNAUTHENTICATED, "Invalid token")

        # auth_middleware.py:119-123 (403 → PERMISSION_DENIED)
        if payload.get("azp") != settings.internal_client_id:
            return _deny(grpc.StatusCode.PERMISSION_DENIED, "Forbidden")

        # auth_middleware.py:124
        return await continuation(handler_call_details)


# https://grpc.io/docs/languages/python/basics/
def create_grpc_server(
    handler: RequestHandler,
    port: int,
    host: str = "0.0.0.0", # All of the computer’s network interfaces (IPv4). Other containers can also be connected in Docker.
) -> tuple[grpc.aio.Server, int]:
    """Build the A2A gRPC server for ``handler``, guarded by ``ServiceTokenInterceptor``.

    The server is returned unstarted: the caller (the app lifespan) starts and
    stops it. Returns the server and the port it is bound to, which is the
    port the OS picked when ``port`` is 0 (used by the tests).
    """

    server = grpc.aio.server(interceptors=(ServiceTokenInterceptor(),))
    # https://a2a-protocol.org/latest/sdk/python/api/a2a.server.request_handlers.grpc_handler.html#a2a.server.request_handlers.grpc_handler.GrpcHandler
    a2a_pb2_grpc.add_A2AServiceServicer_to_server(GrpcHandler(handler), server)
    bound_port = server.add_insecure_port(f"{host}:{port}")
    return server, bound_port
