#!/usr/bin/env bash
#===============================================================================
#  GALLAZ-OSINT v1.0 - Phone Number OSINT & Geolocation Framework
#  Live sources : Veriphone / Numverify / AbstractAPI / Nominatim(OSM)
#                 Overpass API / ip-api.com / Telegram / WhatsApp
#  Offline      : built-in country calling-code + US area-code tables
#  Usage        : chmod +x gallaz-osint.sh && ./gallaz-osint.sh
#===============================================================================

TOOL_PASSWORD="gallaz8645kanini"
WORK="$HOME/gallaz-osint"
REPORTS="$WORK/reports"
DUMP="$WORK/dumps"
mkdir -p "$REPORTS" "$DUMP"

#------------------------------ CONFIG ------------------------------------------
CONFIG="$WORK/config.sh"
if [[ -f "$CONFIG" ]]; then source "$CONFIG"; fi
NUMVERIFY_KEY="${NUMVERIFY_KEY:-}"     # optional, apilayer.net free tier
ABSTRACT_KEY="${ABSTRACT_KEY:-}"       # optional, abstractapi.com free tier
RADIUS_M="${RADIUS_M:-5000}"           # nearby-place search radius (meters)

R='\033[1;31m'; G='\033[1;32m'; Y='\033[1;33m'; B='\033[1;34m'
M='\033[1;35m'; C='\033[1;36m'; W='\033[0m'

#---------------------- OFFLINE COUNTRY CALLING-CODES ---------------------------
# dial code -> "ISO|Country"
declare -A CC
CC[1]="US|United States / Canada";        CC[7]="RU|Russia / Kazakhstan"
CC[20]="EG|Egypt";                        CC[27]="ZA|South Africa"
CC[30]="GR|Greece";                       CC[31]="NL|Netherlands"
CC[32]="BE|Belgium";                      CC[33]="FR|France"
CC[34]="ES|Spain";                        CC[36]="HU|Hungary"
CC[39]="IT|Italy";                        CC[40]="RO|Romania"
CC[41]="CH|Switzerland";                  CC[43]="AT|Austria"
CC[44]="GB|United Kingdom";               CC[45]="DK|Denmark"
CC[46]="SE|Sweden";                       CC[47]="NO|Norway"
CC[48]="PL|Poland";                       CC[49]="DE|Germany"
CC[51]="PE|Peru";                         CC[52]="MX|Mexico"
CC[53]="CU|Cuba";                         CC[54]="AR|Argentina"
CC[55]="BR|Brazil";                       CC[56]="CL|Chile"
CC[57]="CO|Colombia";                     CC[58]="VE|Venezuela"
CC[60]="MY|Malaysia";                     CC[61]="AU|Australia"
CC[62]="ID|Indonesia";                    CC[63]="PH|Philippines"
CC[64]="NZ|New Zealand";                  CC[65]="SG|Singapore"
CC[66]="TH|Thailand";                     CC[81]="JP|Japan"
CC[82]="KR|South Korea";                  CC[84]="VN|Vietnam"
CC[86]="CN|China";                        CC[90]="TR|Turkey"
CC[91]="IN|India";                        CC[92]="PK|Pakistan"
CC[93]="AF|Afghanistan";                  CC[94]="LK|Sri Lanka"
CC[98]="IR|Iran";                         CC[212]="MA|Morocco"
CC[213]="DZ|Algeria";                     CC[216]="TN|Tunisia"
CC[218]="LY|Libya";                       CC[220]="GM|Gambia"
CC[221]="SN|Senegal";                     CC[233]="GH|Ghana"
CC[234]="NG|Nigeria";                     CC[254]="KE|Kenya"
CC[255]="TZ|Tanzania";                    CC[256]="UG|Uganda"
CC[260]="ZM|Zambia";                      CC[263]="ZW|Zimbabwe"
CC[351]="PT|Portugal";                    CC[353]="IE|Ireland"
CC[354]="IS|Iceland";                     CC[355]="AL|Albania"
CC[356]="MT|Malta";                       CC[357]="CY|Cyprus"
CC[358]="FI|Finland";                     CC[359]="BG|Bulgaria"
CC[370]="LT|Lithuania";                   CC[371]="LV|Latvia"
CC[372]="EE|Estonia";                     CC[373]="MD|Moldova"
CC[375]="BY|Belarus";                     CC[380]="UA|Ukraine"
CC[381]="RS|Serbia";                      CC[385]="HR|Croatia"
CC[386]="SI|Slovenia";                    CC[387]="BA|Bosnia"
CC[389]="MK|North Macedonia";             CC[420]="CZ|Czechia"
CC[421]="SK|Slovakia";                    CC[502]="GT|Guatemala"
CC[503]="SV|El Salvador";                 CC[504]="HN|Honduras"
CC[505]="NI|Nicaragua";                   CC[506]="CR|Costa Rica"
CC[507]="PA|Panama";                      CC[591]="BO|Bolivia"
CC[593]="EC|Ecuador";                     CC[595]="PY|Paraguay"
CC[598]="UY|Uruguay";                     CC[599]="CW|Caribbean NL"
CC[886]="TW|Taiwan";                      CC[852]="HK|Hong Kong"
CC[853]="MO|Macau";                       CC[961]="LB|Lebanon"
CC[962]="JO|Jordan";                      CC[963]="SY|Syria"
CC[964]="IQ|Iraq";                        CC[965]="KW|Kuwait"
CC[966]="SA|Saudi Arabia";                CC[967]="YE|Yemen"
CC[968]="OM|Oman";                        CC[971]="AE|UAE"
CC[972]="IL|Israel";                      CC[973]="BH|Bahrain"
CC[974]="QA|Qatar";                       CC[975]="BT|Bhutan"
CC[976]="MN|Mongolia";                    CC[977]="NP|Nepal"
CC[992]="TJ|Tajikistan";                  CC[993]="TM|Turkmenistan"
CC[994]="AZ|Azerbaijan";                  CC[995]="GE|Georgia"
CC[996]="KG|Kyrgyzstan";                  CC[998]="UZ|Uzbekistan"

#---------------------- OFFLINE US AREA CODES (partial reference) ---------------
declare -A AC
AC[212]="New York, NY"; AC[213]="Los Angeles, CA"; AC[214]="Dallas, TX"
AC[215]="Philadelphia, PA"; AC[216]="Cleveland, OH"; AC[218]="Duluth, MN"
AC[224]="Chicago, IL";     AC[240]="Maryland";      AC[267]="Philadelphia, PA"
AC[301]="Maryland";        AC[305]="Miami, FL";     AC[310]="Los Angeles, CA"
AC[312]="Chicago, IL";     AC[313]="Detroit, MI";   AC[314]="St. Louis, MO"
AC[317]="Indianapolis, IN";AC[323]="Los Angeles, CA";AC[347]="Bronx, NYC"
AC[404]="Atlanta, GA";     AC[408]="San Jose, CA";  AC[410]="Baltimore, MD"
AC[412]="Pittsburgh, PA";  AC[415]="San Francisco, CA"; AC[425]="Seattle, WA"
AC[443]="Baltimore, MD";   AC[469]="Dallas, TX";    AC[470]="Atlanta, GA"
AC[504]="New Orleans, LA"; AC[510]="Oakland, CA";   AC[512]="Austin, TX"
AC[513]="Cincinnati, OH";  AC[516]="Long Island, NY";AC[571]="Northern VA"
AC[602]="Phoenix, AZ";     AC[612]="Minneapolis, MN";AC[615]="Nashville, TN"
AC[617]="Boston, MA";      AC[619]="San Diego, CA"; AC[646]="Manhattan, NYC"
AC[650]="SF Peninsula, CA";AC[702]="Las Vegas, NV"; AC[703]="Northern VA"
AC[713]="Houston, TX";     AC[718]="NYC boroughs";  AC[720]="Denver, CO"
AC[773]="Chicago, IL";     AC[786]="Miami, FL";     AC[818]="Los Angeles, CA"
AC[832]="Houston, TX";     AC[847]="Chicago, IL";   AC[858]="San Diego, CA"
AC[904]="Jacksonville, FL";AC[917]="NYC";           AC[919]="Raleigh, NC"
AC[972]="Dallas, TX"

#-------------------------------- BANNER -----------------------------------------
banner() {
clear
cat <<'EOF'
${C}
   ██████╗  █████╗ ██╗     ██╗      █████╗ ███████╗    ██████╗ ███████╗██╗███╗   ██╗████████╗
  ██╔════╝ ██╔══██╗██║     ██║     ██╔══██╗╚══███╔╝   ██╔═══██╗██╔════╝██║████╗  ██║╚══██╔══╝
  ██║  ███╗███████║██║     ██║     ███████║  ███╔╝    ██║   ██║███████╗██║██╔██╗ ██║   ██║
  ██║   ██║██╔══██║██║     ██║     ██╔══██║ ███╔╝     ██║   ██║╚════██║██║██║╚██╗██║   ██║
  ╚██████╔╝██║  ██║███████╗███████╗██║  ██║███████╗    ╚██████╔╝███████║██║██║ ╚████║   ██║
   ╚═════╝ ╚═╝  ╚═╝╚══════╝╚══════╝╚═╝  ╚═╝╚══════╝     ╚═════╝ ╚══════╝╚═╝╚═╝  ╚═══╝   ╚═╝
${W}
${M}  [ Phone OSINT / Geolocation / Identity Framework - v1.0 ]${W}
EOF
}

#------------------------------ PASSWORD GATE ------------------------------------
check_pass() {
  local pass
  read -s -p "[*] Enter tool password: " pass
  echo
  [[ "$pass" != "$TOOL_PASSWORD" ]] && { echo -e "${R}[!] ACCESS DENIED${W}"; sleep 1; exit 1; }
  echo -e "${G}[+] Access granted. Operator verified.${W}"
}

#------------------------------ DEPENDENCIES -------------------------------------
check_deps() {
  local miss=""
  for c in curl jq; do command -v "$c" >/dev/null 2>&1 || miss="$miss $c"; done
  if [[ -n "$miss" ]]; then
    echo -e "${Y}[!] Missing:$miss${W}"
    read -p "[?] Install now? [y/N] " a
    [[ "$a" == "y" ]] && apt update && apt install -y curl jq
  fi
  echo -e "${G}[+] Dependencies OK${W}"
}

#------------------------------ NUMBER PARSING ------------------------------------
normalize_input() {
  DIGITS=$(echo "$1" | tr -dc '0-9')
  [[ "${DIGITS:0:2}" == "00" ]] && DIGITS="${DIGITS:2}"   # strip 00 intl prefix
}

find_country() {
  local d="$1" p=""
  for len in 3 2 1; do
    p="${d:0:$len}"
    if [[ -n "${CC[$p]+x}" ]]; then
      echo "$p|${CC[$p]}"; return 0
    fi
  done
  return 1
}

parse_number() {
  local found
  if found=$(find_country "$DIGITS"); then
    CC_CODE="${found%%|*}"; CC_INFO="${found#*|}"
    ISO="${CC_INFO%%|*}"; CC_NAME="${CC_INFO#*|}"
    NATIONAL="${DIGITS:${#CC_CODE}}"
  else
    CC_CODE="?"; ISO="?"; CC_NAME="Unknown"; NATIONAL="$DIGITS"
  fi
  E164="+$CC_CODE$NATIONAL"
  D10=""
  [[ "$CC_CODE" == "1" && "${#NATIONAL}" -eq 10 ]] && D10="$NATIONAL"
  AC_CITY=""
  [[ -n "$D10" ]] && AC_CITY="${AC[${D10:0:3}]:-unknown}"
}

#------------------------------ CARRIER / VALIDATION APIS -------------------------
veriphone_lookup() {
  VP_JSON=$(curl -s -m 15 "https://api.veriphone.io/v1/phone/validate?phone=$E164")
  echo "$VP_JSON" > "$DUMP/veriphone_$E164.json"
  V_VALID=$(echo "$VP_JSON"   | jq -r '.phone_valid // .valid // "?"' 2>/dev/null)
  V_LOCATION=$(echo "$VP_JSON"| jq -r '.location // .phone_region // ""' 2>/dev/null)
  V_CARRIER=$(echo "$VP_JSON" | jq -r '.carrier // .phone_carrier // ""' 2>/dev/null)
  V_LINE=$(echo "$VP_JSON"    | jq -r '.line_type // .phone_type // ""' 2>/dev/null)
}

numverify_lookup() {
  NV_JSON=""
  [[ -z "$NUMVERIFY_KEY" ]] && return
  NV_JSON=$(curl -s -m 15 "http://apilayer.net/api/validate?access_key=$NUMVERIFY_KEY&number=$E164")
  echo "$NV_JSON" > "$DUMP/numverify_$E164.json"
}

abstract_lookup() {
  AB_JSON=""
  [[ -z "$ABSTRACT_KEY" ]] && return
  AB_JSON=$(curl -s -m 15 "https://phonevalidation.abstractapi.com/v1/?api_key=$ABSTRACT_KEY&phone=$E164")
  echo "$AB_JSON" > "$DUMP/abstract_$E164.json"
}

carrier_report() {
  echo -e "\n${B}===== CARRIER & VALIDATION =====${W}"
  echo -e " ${G}Number       :${W} $E164"
  echo -e " ${G}Calling code :${W} +$CC_CODE  (${ISO} - ${CC_NAME})"
  [[ -n "$D10" ]] && echo -e " ${G}US area hint :${W} ${AC_CITY} (NPA ${D10:0:3})"
  if [[ -n "$V_LOCATION" ]]; then
    echo -e " ${G}Location     :${W} $V_LOCATION"
    echo -e " ${G}Carrier      :${W} ${V_CARRIER:-n/a}"
    echo -e " ${G}Line type    :${W} ${V_LINE:-n/a}   (mobile/landline/voip)"
    echo -e " ${G}Valid        :${W} ${V_VALID}"
  else
    echo -e " ${Y}[-] Veriphone returned no data (rate limit?). Raw: $VP_JSON${W}"
  fi
  [[ -n "$NV_JSON" ]] && echo -e " ${C}[numverify] $(echo "$NV_JSON" | jq -c '{valid,location,carrier,line_type,country_name}' 2>/dev/null)${W}"
  [[ -n "$AB_JSON" ]] && echo -e " ${C}[abstract]  $(echo "$AB_JSON" | jq -c '{valid,location,carrier,line_type,country_name}' 2>/dev/null)${W}"

  { echo "<h2>Carrier &amp; Validation</h2><div class='box'><table>"
    echo "<tr><th>Number</th><td>$E164</td></tr><tr><th>Calling code</th><td>+$CC_CODE ($ISO - $CC_NAME)</td></tr>"
    echo "<tr><th>Location (API)</th><td>${V_LOCATION:-n/a}</td></tr><tr><th>Carrier</th><td>${V_CARRIER:-n/a}</td></tr>"
    echo "<tr><th>Line type</th><td>${V_LINE:-n/a}</td></tr><tr><th>Valid</th><td>${V_VALID:-?}</td></tr>"
    [[ -n "$D10" ]] && echo "<tr><th>Area (offline)</th><td>${AC_CITY} (NPA ${D10:0:3})</td></tr>"
    echo "</table></div>"
  } >> "$BODY"
}

#------------------------------ PRESENCE / IDENTITY ---------------------------------
presence_check() {
  local tg title
  echo -e "\n${B}===== PRESENCE / IDENTITY =====${W}"
  tg=$(curl -sL -m 12 -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" "https://t.me/+${E164//+/}")
  title=$(echo "$tg" | grep -oP '<meta property="og:title" content="\K[^"]+' | head -1)
  if [[ -n "$title" && "$title" != "Telegram" ]]; then
    echo -e " ${G}[+] Telegram account found : $title${W}"
  else
    echo -e " ${Y}[-] No public Telegram profile exposed for $E164${W}"
    title="none found (privacy setting)"
  fi
  echo -e " ${C}[*] WhatsApp chat link     : https://wa.me/${E164//+/}${W}"
  WA_CHECK=$(curl -s -m 10 "https://web.whatsapp.com/check?phone=${E164//+/}")
  echo -e " ${Y}[*] WhatsApp legacy check  : ${WA_CHECK:-no response (endpoint deprecated)}${W}"

  { echo "<h2>Messaging Presence</h2><div class='box'>"
    echo "Telegram profile: ${title}<br>"
    echo "WhatsApp: <a href='https://wa.me/${E164//+/}'>https://wa.me/${E164//+/}</a><br>"
    echo "WhatsApp legacy check: ${WA_CHECK:-no response}"
    echo "</div>"
  } >> "$BODY"
}

#------------------------------ OSINT DORK LINKS ------------------------------------
dork_gen() {
  local n="${E164//+/}" q="%22$n%22"
  echo -e "\n${B}===== OSINT DORK LINKS (identity / owner name) =====${W}"
  {
    echo "Google      : https://www.google.com/search?q=$q"
    echo "DuckDuckGo  : https://duckduckgo.com/?q=$q"
    echo "Bing        : https://www.bing.com/search?q=$q"
    echo "Facebook    : https://www.facebook.com/search/top?q=$n"
    echo "Twitter/X   : https://twitter.com/search?q=$n"
    echo "Instagram   : https://www.instagram.com/web/search/topsearch/?query=$n"
    echo "Reddit      : https://www.reddit.com/search/?q=$n"
    echo "GitHub      : https://github.com/search?q=$n&type=code"
    echo "Pastebin    : https://www.google.com/search?q=site:pastebin.com+$n"
    if [[ -n "$D10" ]]; then
      echo "TruePeople  : https://www.truepeoplesearch.com/results?phoneno=$D10"
      echo "Whitepages  : https://www.whitepages.com/phone/$D10"
      echo "Nuwber      : https://nuwber.com/phone/$D10"
      echo "SpyDialer   : https://www.spydialer.com/default.aspx?phonenum=$D10"
      echo "Truecaller  : https://www.truecaller.com/search/us/$D10"
    fi
    echo "Phonebook.cz: https://phonebook.cz"
  } | tee "$DUMP/dorks_$E164.txt"

  { echo "<h2>Identity Sources (open links manually)</h2><div class='box'><ul>"
    sed 's|^\([^:]*\): \(.*\)$|<li><b>\1</b>: <a href="\2">\2</a></li>|' "$DUMP/dorks_$E164.txt"
    echo "</ul></div>"
  } >> "$BODY"
}

#------------------------------ GEOLOCATION ------------------------------------------
geo_city() {
  local loc="$1" js
  [[ -z "$loc" ]] && return 1
  echo -e "\n${B}===== GEOLOCATION (city-level) =====${W}"
  js=$(curl -s -m 15 -G -A "GallazOSINT/1.0" "https://nominatim.openstreetmap.org/search" \
       --data-urlencode "q=$loc" --data-urlencode "format=json" --data-urlencode "limit=1")
  echo "$js" > "$DUMP/geo_$E164.json"
  LAT=$(echo "$js" | jq -r '.[0].lat // empty' 2>/dev/null)
  LON=$(echo "$js" | jq -r '.[0].lon // empty' 2>/dev/null)
  ADDR=$(echo "$js" | jq -r '.[0].display_name // empty' 2>/dev/null)
  if [[ -n "$LAT" && -n "$LON" ]]; then
    echo -e " ${G}[+] Coordinates : $LAT, $LON${W}"
    echo -e " ${G}[+] Address     : ${ADDR:-$loc}${W}"
    echo -e " ${C}[*] Google Maps : https://www.google.com/maps?q=$LAT,$LON${W}"
    echo -e " ${C}[*] OSM         : https://www.openstreetmap.org/?mlat=$LAT&mlon=$LON&zoom=14${W}"
  else
    echo -e " ${Y}[-] Could not geocode '$loc'${W}"
  fi
}

geo_ip() {
  local ip="$1" js
  echo -e "\n${B}===== IP GEOLOCATION (near-exact) =====${W}"
  js=$(curl -s -m 12 "http://ip-api.com/json/$ip?fields=status,message,country,regionName,city,lat,lon,isp,org,as,timezone")
  echo "$js" > "$DUMP/ipgeo_$ip.json"
  echo "$js" | jq . 2>/dev/null || echo "$js"
  IP_LAT=$(echo "$js" | jq -r '.lat // empty' 2>/dev/null)
  IP_LON=$(echo "$js" | jq -r '.lon // empty' 2>/dev/null)
  if [[ -n "$IP_LAT" && -n "$IP_LON" ]]; then
    echo -e " ${G}[+] Map: https://www.google.com/maps?q=$IP_LAT,$IP_LON${W}"
    read -p "[?] Show nearby famous places around this IP? [y/N] " a
    [[ "$a" == "y" ]] && nearby_places "$IP_LAT" "$IP_LON" "$RADIUS_M"
  fi
}

#------------------------------ NEARBY PLACES (Overpass/OSM) --------------------------
nearby_places() {
  local lat="$1" lon="$2" radius="${3:-$RADIUS_M}" q js
  echo -e "\n${B}===== NEARBY FAMOUS PLACES / BUILDINGS (${radius}m) =====${W}"
  q='[out:json][timeout:30];('
  q+='node["tourism"="attraction"](around:'"$radius,$lat,$lon"');'
  q+='node["tourism"="museum"](around:'"$radius,$lat,$lon"');'
  q+='node["historic"="monument"](around:'"$radius,$lat,$lon"');'
  q+='node["tourism"="viewpoint"](around:'"$radius,$lat,$lon"');'
  q+='node["amenity"="hospital"](around:'"$radius,$lat,$lon"');'
  q+='node["amenity"="university"](around:'"$radius,$lat,$lon"');'
  q+='node["shop"="mall"](around:'"$radius,$lat,$lon"');'
  q+='node["leisure"="stadium"](around:'"$radius,$lat,$lon"');'
  q+='node["aeroway"="aerodrome"](around:'"$radius,$lat,$lon"');'
  q+='node["tourism"="hotel"](around:'"$radius,$lat,$lon"');'
  q+='node["amenity"="restaurant"](around:'"$radius,$lat,$lon"');'
  q+=');out center 40;'
  js=$(curl -s -m 40 --data-urlencode "data=$q" "https://overpass-api.de/api/interpreter")
  echo "$js" > "$DUMP/overpass_$E164.json"
  POIS_TEXT=$(echo "$js" | jq -r '.elements[]? | select(.tags.name != null) | "\(.tags.name)  [\((.tags.tourism // .tags.historic // .tags.amenity // .tags.shop // .tags.leisure // .tags.aeroway) // "poi")]"' 2>/dev/null | sort -u | head -40)
  if [[ -n "$POIS_TEXT" ]]; then
    echo "$POIS_TEXT" | sed 's/^/ ${G}•${W} /'
  else
    echo -e " ${Y}[-] No POIs returned (try larger radius or different area)${W}"
  fi
}

#------------------------------ REPORT GENERATION -------------------------------------
gen_html() {
  local f="$REPORTS/report_$E164.html"
  {
    echo "<!DOCTYPE html><html lang='en'><head><meta charset='utf-8'>"
    echo "<title>GALLAZ-OSINT Report - $E164</title><style>"
    echo "body{background:#0d1117;color:#c9d1d9;font-family:'Segoe UI',Arial,sans-serif;margin:2em auto;max-width:900px}"
    echo "h1{color:#58a6ff}h2{color:#79c0ff;border-bottom:1px solid #30363d;padding-bottom:.2em}"
    echo "table{border-collapse:collapse;width:100%;margin:.5em 0}"
    echo "td,th{border:1px solid #30363d;padding:6px 10px;text-align:left}th{background:#161b22}"
    echo "a{color:#58a6ff}.box{background:#161b22;border:1px solid #30363d;border-radius:8px;padding:12px;margin:10px 0}"
    echo "li{margin:3px 0}</style></head><body>"
    echo "<h1>&#128270; GALLAZ-OSINT Report</h1>"
    echo "<div class='box'>Generated: $(date '+%Y-%m-%d %H:%M:%S %Z')<br>Target: <b>$E164</b></div>"
    cat "$BODY"
    echo "</body></html>"
  } > "$f"
  echo -e "${G}[+] HTML report : $f${W}"
}

#------------------------------ FULL SWEEP ----------------------------------------------
scan_number() {
  local input="$1"
  normalize_input "$input"
  if [[ -z "$DIGITS" ]]; then echo -e "${R}[!] No digits in input${W}"; return 1; fi
  parse_number
  if [[ "$CC_CODE" == "?" ]]; then
    echo -e "${Y}[!] Could not auto-detect country code.${W}"
    read -p "[?] Enter calling code (e.g. 44, 254, 1): " cc
    cc="${cc//[^0-9]/}"
    DIGITS="$cc$NATIONAL"; parse_number
  fi
  echo "$E164" > "$WORK/last_number"
  BODY="$DUMP/body_$E164.txt"; : > "$BODY"

  echo -e "\n${B}══════════ SCAN: $E164 ══════════${W}"
  veriphone_lookup; numverify_lookup; abstract_lookup
  carrier_report
  presence_check
  dork_gen
  # geolocation: prefer API location, fall back to US area-code table
  if [[ -n "$V_LOCATION" ]]; then
    geo_city "$V_LOCATION"
  elif [[ -n "$D10" && "$AC_CITY" != "unknown" ]]; then
    geo_city "$AC_CITY"
  fi
  if [[ -n "$LAT" && -n "$LON" ]]; then
    nearby_places "$LAT" "$LON" "$RADIUS_M"
    local bbox
    bbox=$(awk -v lon="$LON" -v lat="$LAT" 'BEGIN{printf "%f,%f,%f,%f", lon-0.05, lat-0.03, lon+0.05, lat+0.03}')
    { echo "<h2>Geolocation</h2><div class='box'>"
      echo "Coordinates: $LAT, $LON<br>Address: ${ADDR:-n/a}<br>"
      echo "<a href='https://www.google.com/maps?q=$LAT,$LON'>Google Maps</a> | "
      echo "<a href='https://www.openstreetmap.org/?mlat=$LAT&amp;mlon=$LON&amp;zoom=14'>OpenStreetMap</a><br>"
      echo "<iframe width='100%' height='300' src='https://www.openstreetmap.org/export/embed.html?bbox=$bbox&amp;layer=mapnik&amp;marker=$LAT,$LON'></iframe>"
      echo "</div>"
    } >> "$BODY"
    { echo "<h2>Nearby Famous Places / Buildings</h2><div class='box'><ul>"
      [[ -n "$POIS_TEXT" ]] && echo "$POIS_TEXT" | sed 's|^|<li>|; s|$|</li>|'
      echo "</ul></div>"
    } >> "$BODY"
  else
    echo -e " ${Y}[-] No coordinates derived from number. Use IP geolocation (menu 5) for near-exact fixes.${W}"
  fi
  gen_html
  echo -e "${G}[+] Sweep complete for $E164 — raw JSON in $DUMP/ , reports in $REPORTS/${W}"
}

#------------------------------ MENU -----------------------------------------------
main_menu() {
  while true; do
    banner
    echo -e "${B}================= MAIN MENU =================${W}"
    echo -e " ${G}1${W})  Full OSINT sweep      (number → everything)"
    echo -e " ${G}2${W})  Validate + carrier    (code, country, operator)"
    echo -e " ${G}3${W})  Presence & identity   (Telegram/WhatsApp + dorks)"
    echo -e " ${G}4${W})  Geolocation + nearby famous places"
    echo -e " ${G}5${W})  IP geolocation        (near-exact, feed C2 listener IPs)"
    echo -e " ${G}6${W})  Dork links only"
    echo -e " ${G}7${W})  Batch scan            (file with numbers, one per line)"
    echo -e " ${G}8${W})  View reports"
    echo -e " ${G}9${W})  Edit API config       (numverify/abstract keys, radius)"
    echo -e " ${G}10${W}) Exit"
    echo -e "${B}============================================${W}"
    read -p "[?] Choose: " c
    case "$c" in
      1) read -p "[?] Phone number: " n; scan_number "$n" ;;
      2) read -p "[?] Phone number: " n; scan_number "$n";;
      3) read -p "[?] Phone number: " n; normalize_input "$n"; parse_number
         [[ "$CC_CODE" == "?" ]] && { echo -e "${R}[!] Unknown country code${W}"; continue; }
         presence_check; dork_gen ;;
      4) read -p "[?] Phone number (or 'last'): " n
         [[ "$n" == "last" ]] && n=$(cat "$WORK/last_number" 2>/dev/null)
         normalize_input "$n"; parse_number
         echo -e "${Y}[*] Number location comes from carrier data; running geocode+POIs...${W}"
         veriphone_lookup
         if [[ -n "$V_LOCATION" ]]; then geo_city "$V_LOCATION"
         elif [[ -n "$D10" && "$AC_CITY" != "unknown" ]]; then geo_city "$AC_CITY"; fi
         [[ -n "$LAT" && -n "$LON" ]] && nearby_places "$LAT" "$LON" "$RADIUS_M" ;;
      5) read -p "[?] IP address: " ip; geo_ip "$ip" ;;
      6) read -p "[?] Phone number: " n; normalize_input "$n"; parse_number; dork_gen ;;
      7) read -p "[?] File path: " f
         while IFS= read -r line; do
           [[ -z "$line" ]] && continue
           scan_number "$line"
         done < "$f" ;;
      8) ls -la "$REPORTS"; read -p "[?] Open last report in browser? [y/N] " a
         [[ "$a" == "y" ]] && { local f; f=$(ls -t "$REPORTS"/*.html | head -1); xdg-open "$f" 2>/dev/null & } ;;
      9) read -p "[?] Numverify key (Enter=skip): " k1
         read -p "[?] AbstractAPI key (Enter=skip): " k2
         read -p "[?] POI radius meters [$RADIUS_M]: " r
         cat > "$CONFIG" <<EOF
NUMVERIFY_KEY="$k1"
ABSTRACT_KEY="$k2"
RADIUS_M="${r:-$RADIUS_M}"
EOF
         source "$CONFIG"; echo -e "${G}[+] Config saved: $CONFIG${W}" ;;
      10) exit 0 ;;
      *) echo -e "${R}[!] Invalid${W}"; sleep 1 ;;
    esac
    read -p "[?] Enter to continue..."
  done
}

#================================ ENTRY ============================================
banner
check_pass
check_deps
main_menu
