/// Himla Väders egen server (Cloudflare Worker, `worker/` i repot): MET:s
/// nowcast, Trafikverkets väglag, ortnamn och grannländernas moln går via
/// den, så att svaren cachas för alla i samma ruta och nycklarna inte ligger
/// i appen; feedbacken skickas som mejl därifrån. Open-Meteo och SMHI
/// hämtar appen själv.
const apiHost = 'api.himlaweather.com';
