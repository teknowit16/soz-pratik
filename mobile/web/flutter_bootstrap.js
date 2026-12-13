{{flutter_js}}
{{flutter_build_config}}

// Flutter's service worker is deprecated; loading without it keeps deploys
// from being served stale.
_flutter.loader.load();
