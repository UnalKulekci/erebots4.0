from __future__ import annotations

import grpc
from a2a.server.request_handlers import GrpcHandler, RequestHandler
from a2a.types import a2a_pb2_grpc

from erebots.config import settings
from erebots.security.keycloak import KeycloakError, decode_token


def _deny(code: grpc.StatusCode, message: str) -> grpc.RpcMethodHandler:
    async def abort(request, context):
        await context.abort(code, message)

    return grpc.unary_unary_rpc_method_handler(abort)


# https://grpc.io/docs/languages/python/basics/
def create_grpc_server(
    handler: RequestHandler,
    port: int,
    host: str = "0.0.0.0", # All of the computer’s network interfaces (IPv4). Other containers can also be connected in Docker.
) -> tuple[grpc.aio.Server, int]:

    server = grpc.aio.server()
    # https://a2a-protocol.org/latest/sdk/python/api/a2a.server.request_handlers.grpc_handler.html#a2a.server.request_handlers.grpc_handler.GrpcHandler
    a2a_pb2_grpc.add_A2AServiceServicer_to_server(GrpcHandler(handler), server)
    bound_port = server.add_insecure_port(f"{host}:{port}")
    return server, bound_port
