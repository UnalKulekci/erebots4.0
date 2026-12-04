// Login'den once secilen assistant'larin bilgileri.
// Her assistant ayri bir Erebots kurulumu: kendi sunucusu ve kendi Keycloak realm'i var.

class Assistant {
  final String name;        // ekranda gorunen ad
  final String description; // ekranda adin altinda gorunen kisa aciklama
  final String url;         // Erebots sunucusunun adresi (chat istekleri buraya gider)
  final String iss;         // Keycloak realm'inin adresi (login burada olur)
  final String clientId;    // Keycloak'taki client'in adi

  const Assistant({
    required this.name,
    required this.description,
    required this.url,
    required this.iss,
    required this.clientId,
  });
}

// Uygulamadaki assistant listesi
const List<Assistant> assistants = [
  Assistant(
    name: 'Erebots',
    description: 'Unit conversions',
    url: 'https://app1.erebots.local',
    iss: 'https://app1-auth.erebots.local/realms/erebots',
    clientId: 'erebots-mobile',
  ),
  Assistant(
    name: 'Personal',
    description: 'Your personal notes and details',
    url: 'https://app2.erebots.local',
    iss: 'https://app2-auth.erebots.local/realms/erebots',
    clientId: 'erebots-mobile',
  ),

  // Yani bir asistan olusturulursa buraya eklenmeli
];

// Kullanicinin sectigi assistant. Basta ilk assistant.
// Secim sayfasi, karta tiklaninca bunu degistirir; Home ve Chat sayfalari adini gosterir.
Assistant selectedAssistant = assistants[0];
