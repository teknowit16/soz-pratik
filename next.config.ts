import type { NextConfig } from "next";

const securityHeaders = [
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  { key: "Permissions-Policy", value: "microphone=(self), camera=(), geolocation=()" },
  { key: "X-Frame-Options", value: "SAMEORIGIN" },
];

// The Flutter build uses content-hashed entrypoints and assets, so only the
// files that point at them must be revalidated for a new deploy to show up.
const revalidate = [{ key: "Cache-Control", value: "no-cache" }];

const nextConfig: NextConfig = {
  devIndicators: false,
  cacheComponents: true,
  partialPrefetching: true,
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
  redirects() {
    return [{ source: "/", destination: "/app", permanent: false }];
  },
  rewrites() {
    return [{ source: "/app", destination: "/app/index.html" }];
  },
  headers() {
    return [
      { source: "/:path*", headers: securityHeaders },
      {
        source: "/soz-pratik.apk",
        headers: [
          { key: "Content-Type", value: "application/vnd.android.package-archive" },
          { key: "Content-Disposition", value: 'attachment; filename="soz-pratik.apk"' },
          ...revalidate,
        ],
      },
      { source: "/app", headers: revalidate },
      { source: "/app/index.html", headers: revalidate },
      { source: "/app/flutter_bootstrap.js", headers: revalidate },
      { source: "/app/manifest.json", headers: revalidate },
      { source: "/app/canvaskit/:path*", headers: revalidate },
      { source: "/app/drift_worker.js", headers: revalidate },
      { source: "/app/sqlite3.wasm", headers: revalidate },
      {
        source: "/app/assets/packages/record_web/assets/js/record.worklet.js",
        headers: revalidate,
      },
    ];
  },
};

export default nextConfig;
