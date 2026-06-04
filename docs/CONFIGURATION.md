# 🔧 Guide de Configuration — Portail Captif pfSense

> Ce guide décrit la configuration complète du portail captif, des utilisateurs et des jetons (vouchers).

---

## 1. Activer le Portail Captif

Dans le WebGUI pfSense (`https://192.168.5.1`) :

**Services → Captive Portal → Add**

### Créer la zone `ZonePortal`

| Paramètre | Valeur |
|-----------|--------|
| Zone name | `ZonePortal` |
| Zone descr. | `Portail Captif École Polytechnique` |

Cliquer **Save & Continue**.

---

## 2. Configurer les paramètres de la zone

### Onglet — Configuration

| Paramètre | Valeur | Explication |
|-----------|--------|-------------|
| Enable | ✅ Oui | Activer le portail sur cette zone |
| Interface | `LAN` | Interface surveillée |
| Maximum concurrent connections | `50` | Limite de sessions simultanées |
| Idle timeout | `10` minutes | Déconnexion si inactif |
| Hard timeout | `60` minutes | Durée maximale absolue d'une session |
| Traffic quota | `102400` Ko (100 Mo) | Quota de données par session |
| Logout popup window | ✅ Oui | Fenêtre popup de déconnexion |
| Pre-authentication redirect URL | *(laisser vide)* | |
| After authentication redirect URL | *(laisser vide)* | |
| Concurrent user logins | `Allow` | Permettre plusieurs sessions par user |
| MAC filtering | ✅ Enable | Filtrage par adresse MAC |
| **Authentication method** | `Local User Manager / Vouchers` | Double auth |

---

## 3. Personnaliser la page de connexion

### Onglet — HTML Page Contents

Remplacer la page par défaut par une page personnalisée avec :
- Logo de l'École Polytechnique d'Agadir
- Fond campus
- Deux onglets : **Compte** et **Voucher**
- Notification : `"You must log in"`

```html
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <title>Portail Captif — École Polytechnique</title>
  <style>
    body {
      font-family: Arial, sans-serif;
      background: #1E3A5F;
      display: flex;
      justify-content: center;
      align-items: center;
      min-height: 100vh;
      margin: 0;
    }
    .card {
      background: white;
      border-radius: 12px;
      padding: 40px;
      width: 380px;
      box-shadow: 0 8px 32px rgba(0,0,0,0.3);
    }
    .logo { text-align: center; margin-bottom: 20px; }
    .logo img { width: 120px; }
    h2 { text-align: center; color: #1E3A5F; }
    .tabs { display: flex; margin-bottom: 20px; }
    .tab {
      flex: 1;
      padding: 10px;
      text-align: center;
      cursor: pointer;
      border-bottom: 2px solid #ddd;
    }
    .tab.active { border-bottom: 2px solid #1E3A5F; color: #1E3A5F; font-weight: bold; }
    input[type=text], input[type=password] {
      width: 100%;
      padding: 10px;
      margin: 8px 0;
      border: 1px solid #ddd;
      border-radius: 6px;
      box-sizing: border-box;
    }
    button {
      width: 100%;
      padding: 12px;
      background: #1E3A5F;
      color: white;
      border: none;
      border-radius: 6px;
      cursor: pointer;
      font-size: 16px;
    }
    button:hover { background: #D4A017; }
  </style>
</head>
<body>
  <div class="card">
    <div class="logo">
      <img src="logo-ecole.png" alt="École Polytechnique d'Agadir"/>
    </div>
    <h2>🔐 Accès Réseau</h2>
    <p style="text-align:center; color:#888;">You must log in to access the Internet.</p>
    <div class="tabs">
      <div class="tab active" onclick="showTab('compte')">Compte</div>
      <div class="tab" onclick="showTab('voucher')">Voucher</div>
    </div>
    <form method="post" action="$PORTAL_ACTION$">
      <input type="hidden" name="redirurl" value="$PORTAL_REDIRURL$"/>
      <div id="tab-compte">
        <input type="text" name="auth_user" placeholder="Nom d'utilisateur"/>
        <input type="password" name="auth_pass" placeholder="Mot de passe"/>
      </div>
      <div id="tab-voucher" style="display:none">
        <input type="text" name="auth_voucher" placeholder="Code voucher"/>
      </div>
      <button type="submit">Se connecter</button>
    </form>
  </div>
  <script>
    function showTab(tab) {
      document.getElementById('tab-compte').style.display = tab === 'compte' ? 'block' : 'none';
      document.getElementById('tab-voucher').style.display = tab === 'voucher' ? 'block' : 'none';
    }
  </script>
</body>
</html>
```

---

## 4. Créer un utilisateur local

**System → User Manager → Add**

| Champ | Valeur |
|-------|--------|
| Username | `client1` |
| Password | `(mot de passe fort)` |
| Full name | `Client Test 1` |
| Privileges | `Captive Portal Login` |

Cliquer **Save**.

---

## 5. Configurer les Vouchers (Jetons)

**Services → Captive Portal → ZonePortal → Vouchers**

### Créer un Roll de jetons

| Paramètre | Valeur |
|-----------|--------|
| Roll # | `101` |
| Minutes per ticket | `300` (5 heures) |
| Count | `50` tickets |
| Comment | `Roll test Roll 101` |

1. Cliquer **Generate new vouchers**
2. Télécharger le fichier CSV avec les codes
3. Distribuer les codes aux utilisateurs

> Les vouchers utilisent un chiffrement **RSA 64-bit**. Chaque code est à usage unique.

---

## 6. Règles Firewall automatiques

pfSense crée automatiquement les règles nécessaires pour le portail captif :
- Redirection HTTP (port 80) → page d'authentification (port 8002)
- Blocage de tout trafic non authentifié vers le WAN
- Autorisation du trafic des clients authentifiés

Pour vérifier : **Firewall → Rules → LAN**

---

## 7. Vérification de la configuration

Depuis Ubuntu, ouvrir Firefox et naviguer vers :
```
http://neverssl.com
```

→ Doit être redirigé vers : `http://192.168.5.1:8002/index.php?zone=zoneportal`

### Tester l'authentification

**Avec un compte utilisateur :**
```
Username : client1
Password : (votre mot de passe)
→ Session active : "Vous êtes connecté au réseau Internet"
```

**Avec un voucher :**
```
Code : (copier un code du CSV Roll 101)
→ Accès accordé pour 300 minutes
```

---

## 8. Surveiller les sessions actives

**Status → Captive Portal → ZonePortal**

Affiche pour chaque session :
- Adresse IP du client
- Adresse MAC
- Durée de connexion
- Bande passante consommée (upload / download)
- Nom d'utilisateur ou code voucher utilisé

---

> **Retour** : [README.md](../README.md) | **Installation** : [INSTALLATION.md](INSTALLATION.md)
