# 🚀 Guide d'Installation — pfSense CE 2.7.0

> Ce guide décrit l'installation complète de pfSense CE dans VMware Workstation pour le projet Portail Captif.

---

## Prérequis

- **VMware Workstation** (version 16 ou supérieure recommandée)
- **ISO pfSense CE 2.7.0** — [Télécharger sur netgate.com](https://www.pfsense.org/download/)
  - Choisir : Architecture `AMD64`, Console `VGA`, Format `ISO`
- **RAM disponible** : minimum 4 GB (2 GB pour pfSense + 2 GB pour Ubuntu)
- **Espace disque** : minimum 20 GB libres

---

## Étape 1 — Configurer VMnet2 dans VMware

Avant de créer les VMs, il faut configurer un réseau virtuel isolé.

1. Ouvrir **VMware Workstation** → `Edit` → `Virtual Network Editor`
2. Cliquer sur **Add Network** → choisir `VMnet2`
3. Configurer :
   - Type : **Host-only**
   - Subnet IP : `192.168.5.0`
   - Subnet mask : `255.255.255.0`
   - **Désactiver** DHCP VMware (pfSense gèrera le DHCP)
4. Cliquer **Apply** puis **OK**

---

## Étape 2 — Créer la VM pfSense

1. **New Virtual Machine Wizard** → `Custom (advanced)`
2. Compatibility : laisser par défaut
3. **Guest OS** : `Other` → `FreeBSD 13 or later versions 64-bit`
4. Nom : `pfSense-CE-2.7.0`
5. **Processors** : 1 CPU, 1 Core
6. **Memory** : 1024 MB (1 GB minimum)
7. **Network** :
   - **Adapter 1** : NAT *(ce sera le WAN)*
   - Ajouter un **Adapter 2** : Custom → `VMnet2` *(ce sera le LAN)*
8. **Hard Disk** : 20 GB, SCSI
9. **CD/DVD** : Attacher l'ISO pfSense CE 2.7.0

---

## Étape 3 — Installer pfSense

1. Démarrer la VM → l'installeur pfSense se lance
2. Accepter les termes → `Install pfSense`
3. Keymap : `Continue with default keymap`
4. Partitioning : **Auto (UFS) — BIOS** → `Entire Disk`
5. Confirmer et lancer l'installation
6. À la fin : `Reboot` (retirer l'ISO avant le redémarrage)

---

## Étape 4 — Assigner les interfaces

Au premier démarrage, pfSense demande de configurer les interfaces :

```
Do VLANs need to be set up first? → n

Enter the WAN interface name: em0
Enter the LAN interface name: em1
```

Confirmer avec `y`.

---

## Étape 5 — Configurer l'IP LAN

Dans le menu console pfSense :

```
2) Set interface(s) IP address
→ 2 (LAN)
→ IP : 192.168.5.1
→ Subnet : 24
→ Gateway : laisser vide (Enter)
→ IPv6 : laisser vide (Enter)
→ Enable DHCP server? y
   Start : 192.168.5.100
   End   : 192.168.5.200
→ Revert to HTTP? n
```

---

## Étape 6 — Accéder au WebGUI

Depuis la VM Ubuntu (connectée sur VMnet2) :

1. Ouvrir Firefox
2. Naviguer vers : `https://192.168.5.1`
3. Accepter le certificat auto-signé
4. Identifiants par défaut :
   - **Login** : `admin`
   - **Mot de passe** : `pfsense`

> ⚠️ **Changer le mot de passe admin immédiatement après connexion !**

---

## Étape 7 — Setup Wizard

Suivre le wizard de configuration initiale :

| Champ | Valeur |
|-------|--------|
| Hostname | `pfSense` |
| Domain | `local` |
| Primary DNS | `8.8.8.8` |
| Secondary DNS | `8.8.4.4` |
| Timezone | `Africa/Casablanca` |
| WAN Type | `DHCP` |

Finaliser avec **Reload** → pfSense est opérationnel.

---

## Étape 8 — Créer la VM Ubuntu Client

1. Nouvelle VM → `Ubuntu 64-bit`
2. Nom : `Ubuntu-22.04-Client`
3. RAM : 2 GB
4. Network Adapter : Custom → `VMnet2`
5. Installer Ubuntu 22.04 normalement
6. Vérifier l'IP obtenue :
   ```bash
   ifconfig
   # → inet 192.168.5.117 (ou autre adresse dans 192.168.5.100-200)
   ```

---

## ✅ Vérification finale

Depuis Ubuntu, tester :

```bash
# Ping du routeur pfSense
ping 192.168.5.1

# Accès au dashboard
# Ouvrir Firefox → https://192.168.5.1

# Tenter d'accéder à un site HTTP (sera redirigé vers le portail)
# Firefox → http://neverssl.com
```

Si la redirection vers le portail captif s'affiche → installation réussie ✅

---

> **Suite** : Voir [CONFIGURATION.md](CONFIGURATION.md) pour configurer le portail captif.
