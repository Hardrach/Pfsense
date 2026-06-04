<div align="center">

<img src="https://www.pfsense.org/img/pfSense-logo-nav.png" alt="pfSense Logo" width="220"/>

# 🔐 Portail Captif pfSense

**Étude et Mise en Place d'un Portail Captif sur un Réseau avec pfSense**

[![pfSense](https://img.shields.io/badge/pfSense-CE%202.7.0-0077C8?style=for-the-badge&logo=pfsense&logoColor=white)](https://www.pfsense.org/)
[![VMware](https://img.shields.io/badge/VMware-Workstation-607078?style=for-the-badge&logo=vmware&logoColor=white)](https://www.vmware.com/)
[![Ubuntu](https://img.shields.io/badge/Ubuntu-22.04%20LTS-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)](https://ubuntu.com/)
[![FreeBSD](https://img.shields.io/badge/FreeBSD-14.0-AB2B28?style=for-the-badge&logo=freebsd&logoColor=white)](https://www.freebsd.org/)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

<br/>

> Projet réalisé dans le cadre du module **Sécurité Informatique (INF4081)**  
> École Polytechnique d'Agadir — Année universitaire 2025-2026

</div>

---

## 👥 Réalisé par

| Étudiant | Étudiant |
|----------|----------|
| **Yassine Rachid** | **Jassir Matallah** |
| **Nassima Maya** | **Youssra Dardour** |

---

## 📋 Table des matières

- [À propos du projet](#-à-propos-du-projet)
- [Architecture réseau](#-architecture-réseau)
- [Technologies utilisées](#-technologies-utilisées)
- [Prérequis](#-prérequis)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Tests & Résultats](#-tests--résultats)
- [Captures d'écran](#-captures-décran)
- [Aspects sécurité](#-aspects-sécurité)
- [Structure du repo](#-structure-du-repo)

---

## 🎯 À propos du projet

Un **portail captif** est un mécanisme réseau qui intercepte toutes les requêtes HTTP des utilisateurs non authentifiés et les redirige vers une page de connexion. L'accès à Internet est conditionné à l'authentification.

### Cas d'utilisation

| Contexte | Usage |
|----------|-------|
| 🏫 Écoles & Universités | Contrôle de l'accès réseau des étudiants |
| 🏨 Hôtels & Cafés | WiFi payant ou limité dans le temps |
| 🏢 Entreprises | Réseau invité séparé du réseau interne |
| 🏥 Hôpitaux | Accès patients avec traçabilité |

### Objectifs du projet

- ✅ Déployer pfSense CE dans un environnement virtualisé VMware
- ✅ Configurer un portail captif avec double authentification
- ✅ Implémenter une gestion des utilisateurs et des jetons (vouchers)
- ✅ Personnaliser la page d'authentification avec l'identité visuelle de l'école
- ✅ Valider le fonctionnement via des tests complets

---

## 🌐 Architecture réseau

```
┌─────────────────────────────────────────────────────────────────┐
│                        VMware Workstation                        │
│                                                                  │
│   ┌──────────┐     ┌────────────────────────┐                  │
│   │ Internet │     │      pfSense CE         │                  │
│   │   WAN    │────▶│   192.168.208.128 (WAN) │                  │
│   │ (NAT)    │     │   192.168.5.1/24  (LAN) │                  │
│   └──────────┘     │   Port Portail: 8002    │                  │
│                    │   DHCP | DNS | Firewall  │                  │
│                    └────────────┬────────────┘                  │
│                                 │                                │
│                    ┌────────────▼────────────┐                  │
│                    │   VMnet2 — Host-Only     │                  │
│                    │   192.168.5.0/24         │                  │
│                    └──┬──────────┬───────────┘                  │
│                       │          │                               │
│              ┌────────▼──┐  ┌────▼───────┐                     │
│              │ Ubuntu VM │  │ Kali Linux │  ... autres clients  │
│              │192.168.5.117│ │192.168.5.x│  (.100 → .200)      │
│              └───────────┘  └───────────┘                       │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🛠️ Technologies utilisées

| Composant | Version | Rôle |
|-----------|---------|------|
| **pfSense CE** | 2.7.0 (FreeBSD 14.0) | Firewall / Portail captif |
| **VMware Workstation** | — | Hyperviseur de type 2 |
| **Ubuntu** | 22.04 LTS | Client de test principal |
| **Kali Linux** | — | Client de test secondaire |

---

## ⚙️ Prérequis

- VMware Workstation (ou VMware Player)
- ISO pfSense CE 2.7.0 → [Télécharger](https://www.pfsense.org/download/)
- Minimum **4 GB RAM** disponibles pour les VMs
- Réseau VMnet2 configuré en **Host-Only**

---

## 🚀 Installation

Voir le guide complet : **[docs/INSTALLATION.md](docs/INSTALLATION.md)**

### Étapes résumées

```bash
# 1. Créer une VM FreeBSD 64-bit dans VMware
# 2. Attacher l'ISO pfSense CE 2.7.0
# 3. Installation : Auto UFS → reboot
# 4. Assigner les interfaces :
#    WAN → em0 (NAT VMware)
#    LAN → em1 (VMnet2 Host-Only)
# 5. Configurer l'IP LAN
#    → 192.168.5.1/24
# 6. Accéder au WebGUI
#    → https://192.168.5.1
# 7. Setup Wizard
#    → DNS : 8.8.8.8
#    → Timezone : Africa/Casablanca
```

---

## 🔧 Configuration

Voir le guide complet : **[docs/CONFIGURATION.md](docs/CONFIGURATION.md)**

### Paramètres du portail captif

| Paramètre | Valeur |
|-----------|--------|
| Zone | `ZonePortal` |
| Interface | LAN |
| Port HTTP | `8002` |
| Connexions max | 50 |
| Idle timeout | 10 min |
| Hard timeout | 60 min |
| Traffic quota | 100 Mo |
| Authentification | Local DB + Vouchers |

Le fichier de configuration pfSense exporté est disponible ici : **[configs/pfsense-config-backup.xml](configs/pfsense-config-backup.xml)**

---

## ✅ Tests & Résultats

| Test | Méthode | Résultat |
|------|---------|----------|
| Obtention IP DHCP | `ifconfig` Ubuntu | 192.168.5.117 ✅ |
| Ping pfSense | `ping 192.168.5.1` | Réponse reçue ✅ |
| Accès Dashboard | `https://192.168.5.1` | Accessible ✅ |
| Redirection auto HTTP | `http://neverssl.com` | Redirigé portail ✅ |
| Notification navigateur | Firefox Ubuntu | "You must log in" ✅ |
| Identifiants invalides | user/pass erronés | "Connexion refusée" ✅ |
| Login utilisateur | client1 + password | Session active ✅ |
| Login jeton | Voucher Roll 101 | Accès accordé ✅ |
| Navigation Internet | Après auth | Fonctionnel ✅ |
| Déconnexion manuelle | Bouton "Se déconnecter" | Session fermée ✅ |
| Déconnexion auto | Idle timeout 10 min | Session fermée ✅ |

**Bilan : 11/11 tests réussis 🎯**

---

## 📸 Captures d'écran

> Les captures sont disponibles dans le dossier [`screenshots/`](screenshots/)

| Description | Fichier |
|-------------|---------|
| Console pfSense — interfaces WAN/LAN | `screenshots/01-console-pfsense.png` |
| Dashboard pfSense CE 2.7.0 | `screenshots/02-dashboard.png` |
| Configuration portail captif | `screenshots/03-captive-portal-config.png` |
| User Manager — client1 | `screenshots/04-user-manager.png` |
| Vouchers — Roll 101 | `screenshots/05-vouchers.png` |
| IP Ubuntu via DHCP | `screenshots/06-ubuntu-ip.png` |
| Page portail personnalisée | `screenshots/07-portail-page.png` |
| Session active — accès accordé | `screenshots/08-session-active.png` |
| Connexion refusée | `screenshots/09-connexion-refusee.png` |

---

## 🔒 Aspects sécurité

| Mécanisme | Description |
|-----------|-------------|
| 🔒 **Isolation réseau** | VMnet2 Host-Only isole complètement le LAN |
| 🔐 **Double authentification** | Comptes permanents + jetons temporaires RSA |
| ⏱️ **Limitation des sessions** | Idle 10min + Hard 60min + quota 100 Mo |
| 🔑 **Jetons chiffrés RSA** | Vouchers RSA 64-bit, usage unique |
| 📋 **Traçabilité** | Sessions listées avec IP, MAC, durée, bande passante |
| 🛡️ **Règles Firewall** | Seul le trafic authentifié sort vers le WAN |

---

## 📁 Structure du repo

```
Pfsense/
├── README.md                    ← Ce fichier
├── LICENSE
├── .gitignore
├── docs/
│   ├── INSTALLATION.md          ← Guide d'installation détaillé
│   └── CONFIGURATION.md         ← Guide de configuration pfSense
├── configs/
│   └── pfsense-config-backup.xml ← Export XML de la config pfSense
├── scripts/
│   └── check-captive-portal.sh  ← Script de vérification réseau
└── screenshots/
    └── (vos captures d'écran)
```

---

## 📄 Licence

Ce projet est sous licence MIT — voir le fichier [LICENSE](LICENSE) pour plus de détails.

---

<div align="center">

**École Polytechnique d'Agadir — 2025-2026**

*Module INF4081 — Sécurité Informatique — Encadrant : E. Cherrat*

</div>
