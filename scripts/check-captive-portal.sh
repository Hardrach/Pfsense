#!/bin/bash
# =============================================================
# check-captive-portal.sh
# Script de vérification réseau — Projet Portail Captif pfSense
# École Polytechnique d'Agadir — INF4081
# =============================================================

PFSENSE_IP="192.168.5.1"
PORTAL_PORT="8002"
TEST_URL="http://neverssl.com"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=================================================${NC}"
echo -e "${BLUE}  Vérification Portail Captif pfSense CE 2.7.0  ${NC}"
echo -e "${BLUE}=================================================${NC}"
echo ""

# Test 1 — IP DHCP
echo -e "${YELLOW}[1/5] Vérification de l'adresse IP (DHCP pfSense)...${NC}"
MY_IP=$(ip addr show | grep 'inet 192.168.5' | awk '{print $2}' | cut -d'/' -f1)
if [ -n "$MY_IP" ]; then
    echo -e "  ${GREEN}✅ IP obtenue : $MY_IP (plage DHCP pfSense)${NC}"
else
    echo -e "  ${RED}❌ Aucune IP dans 192.168.5.0/24 — Vérifier VMnet2${NC}"
fi
echo ""

# Test 2 — Ping pfSense
echo -e "${YELLOW}[2/5] Ping vers pfSense ($PFSENSE_IP)...${NC}"
if ping -c 3 -W 2 $PFSENSE_IP > /dev/null 2>&1; then
    echo -e "  ${GREEN}✅ pfSense répond au ping${NC}"
else
    echo -e "  ${RED}❌ pfSense ne répond pas — Vérifier la VM pfSense${NC}"
fi
echo ""

# Test 3 — Accès WebGUI
echo -e "${YELLOW}[3/5] Accès au dashboard pfSense (HTTPS)...${NC}"
HTTP_CODE=$(curl -sk -o /dev/null -w "%{http_code}" --max-time 5 https://$PFSENSE_IP 2>/dev/null)
if [ "$HTTP_CODE" = "200" ] || [ "$HTTP_CODE" = "302" ]; then
    echo -e "  ${GREEN}✅ Dashboard accessible (HTTP $HTTP_CODE)${NC}"
else
    echo -e "  ${RED}❌ Dashboard inaccessible (HTTP $HTTP_CODE)${NC}"
fi
echo ""

# Test 4 — Port portail captif
echo -e "${YELLOW}[4/5] Vérification du port portail captif ($PORTAL_PORT)...${NC}"
if nc -zw3 $PFSENSE_IP $PORTAL_PORT > /dev/null 2>&1; then
    echo -e "  ${GREEN}✅ Port $PORTAL_PORT ouvert — Portail captif actif${NC}"
else
    echo -e "  ${RED}❌ Port $PORTAL_PORT fermé — Activer le portail captif dans pfSense${NC}"
fi
echo ""

# Test 5 — Redirection HTTP
echo -e "${YELLOW}[5/5] Test redirection HTTP (neverssl.com)...${NC}"
REDIRECT=$(curl -s -o /dev/null -w "%{redirect_url}" --max-time 5 http://neverssl.com 2>/dev/null)
if echo "$REDIRECT" | grep -q "$PFSENSE_IP:$PORTAL_PORT"; then
    echo -e "  ${GREEN}✅ Redirection vers le portail captif détectée${NC}"
    echo -e "     URL : $REDIRECT"
else
    echo -e "  ${YELLOW}⚠️  Impossible de tester la redirection automatiquement${NC}"
    echo -e "     → Tester manuellement dans Firefox : http://neverssl.com"
fi
echo ""

echo -e "${BLUE}=================================================${NC}"
echo -e "${BLUE}  Résumé — Pour accéder au portail :${NC}"
echo -e "${BLUE}  URL : http://$PFSENSE_IP:$PORTAL_PORT/index.php?zone=zoneportal${NC}"
echo -e "${BLUE}=================================================${NC}"
