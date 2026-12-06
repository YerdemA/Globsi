{{flutter_js}}
{{flutter_build_config}}

// No serviceWorkerSettings: Flutter's own worker only unregisters itself.
// Offline caching is done by offline_sw.js (registered in index.html).
_flutter.loader.load();
