#!/system/bin/sh
# BilluHunter: unload MANUAL modules by name, dependencies after.
# Usage: unload-manual.sh <name|all>
MODDIR=${0%/*}
[ -f "$MODDIR/modules.tsv" ] || MODDIR=.
[ -f "$MODDIR/modules.tsv" ] || MODDIR=/data/adb/modules/billuhunter_nh_modules
norm() { printf "%s" "$1" | tr "-" "_"; }
is_loaded() { grep -q "^$1 " /proc/modules; }
deps_of() {
  while read -r _a _b; do
    if [ "$_a" = "$1" ]; then printf "%s" "$_b"; return 0; fi
  done < "$MODDIR/deps.tsv"
}
VISITED=""
unload_mod() { # module first, then its deps (reverse of load order)
  _n=$(norm "$1")
  case " $VISITED " in *" $_n "*) return 0 ;; esac
  VISITED="$VISITED $_n"
  case "$_n" in wlan|qca_cld3_wlan) echo "SKIP $_n (internal WiFi, never unload here)"; return 0 ;; esac
  if is_loaded "$_n"; then
    if rmmod "$_n" 2>/dev/null; then echo "OK   unloaded $_n"; else echo "FAIL unload $_n (in use?)"; return 1; fi
  else
    echo "---- $_n not loaded"
  fi
  _deps=$(deps_of "$_n")
  if [ -n "$_deps" ]; then
    for _d in $(printf "%s" "$_deps" | tr "," " "); do unload_mod "$_d"; done
  fi
}
if [ $# -lt 1 ]; then echo "Usage: $0 <name|all>"; exit 1; fi
if [ "$1" = "all" ]; then
  # reverse tsv order, manual only, one by one (never bulk force)
  tac "$MODDIR/modules.tsv" 2>/dev/null | while read -r _a _b _c; do
    [ "$_b" = "manual" ] && unload_mod "$_a"
  done
  exit 0
fi
unload_mod "$1"
