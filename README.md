# Éco-Responsable — Application Mobile Agent HYSACAM / Collecteur

> Application terrain Flutter pour les équipes de collecte HYSACAM : tournées ramifiées, carte 3D OSM, pont natif CoMaps (cm://route) pour guidage GPS 100 % hors-ligne, pesée & validation de lots (60 écrans).

## Connexion Backend (Appwrite)

- **Endpoint** : `https://appwrite.kernelforge.codes/v1`
- **Projet** : `ECO-RESPONSABLE`
- **Project ID** : `6b0e8422001e741bee56`
- **Stack cible** : Flutter, Dart, Appwrite Flutter SDK, MapLibre GL, CoMaps Deep-Link (cm://route + geo:)
- **Charte graphique** : Vert Forêt `#114B36` · Or `#E2B04A` · Fond Crème `#FAF9F5`

> **Sécurité** : Copiez `.env.example` vers `.env` en local. Ne committez **jamais** de clé API Appwrite (`APPWRITE_API_KEY`) dans Git.

## Démarrage rapide

```bash
git clone https://github.com/Masteroy12345/eco-mobile-agent.git
cd eco-mobile-agent
cp .env.example .env
```

## Écosystème des dépôts Éco-Responsable

| Dépôt | Rôle | Stack |
| :--- | :--- | :--- |
| [`eco-backend-appwrite`](https://github.com/Masteroy12345/eco-backend-appwrite) | Backend BaaS, BDD, Storage & Functions | Appwrite (`appwrite.kernelforge.codes`) |
| [`eco-ussd-gateway`](https://github.com/Masteroy12345/eco-ussd-gateway) | Passerelle USSD (`*123#`) & SMS (60 écrans) | Node.js / TypeScript + Appwrite |
| [`eco-mobile-citoyen`](https://github.com/Masteroy12345/eco-mobile-citoyen) | App Mobile Citoyen (60 écrans) | Flutter + Appwrite SDK + MapLibre 3D |
| [`eco-mobile-agent`](https://github.com/Masteroy12345/eco-mobile-agent) | App Mobile Agent HYSACAM (60 écrans) | Flutter + Appwrite SDK + MapLibre + CoMaps |
| [`eco-web-marketplace`](https://github.com/Masteroy12345/eco-web-marketplace) | Marketplace B2B/B2C & Bourse BTP (60 écrans) | Next.js / React + Appwrite SDK |
| [`eco-desktop-backoffice`](https://github.com/Masteroy12345/eco-desktop-backoffice) | Back-Office HYSACAM, Mairie & Opérateur (60 écrans) | React / Electron / Tauri + MapLibre 3D |
| [`eco-docs-references`](https://github.com/Masteroy12345/eco-docs-references) | Cahiers des charges, PPTX/PDF, Figma 300 écrans, Carte 3D | Markdown, DOCX, PDF, Figma Plugin |


---
*Projet porté par le collectif **Kernel Forge** (Université de Yaoundé I) & **Ngô Xuan Nam** (Supply Chain & Sustainability) — Candidature **EcoSkills Challenge 2027** & Déploiement Pilote **Yaoundé / HYSACAM**.*
