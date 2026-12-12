# Appens server för byggskripten (källas in med `. server.sh`): adressen
# läggs till när appen byggs (lib/data/api.dart), så att en fork som byggs
# rakt av inte använder vår server. kolla_server stoppar ett bygge där den
# saknas, så att vi aldrig släpper en version utan radar och väglag.
API_HOST=api.himlaweather.com
SERVER_DEFINE=(--dart-define=API_HOST=$API_HOST)

# kolla_server <apk eller aab> <dex-filerna i den>. Kollar Kotlin-delarnas
# BuildConfig.API_HOST: Dart-koden har adressen också i integritetstexterna,
# så libapp.so säger inget; båda får den från samma --dart-define.
kolla_server() {
    if ! unzip -p "$1" "$2" | grep -a -F "$API_HOST" >/dev/null; then
        echo "FEL: serveradressen ($API_HOST) saknas i $1" >&2
        exit 1
    fi
}
