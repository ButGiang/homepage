// Service worker cho Trang chủ và Chi tiêu.
// Trang luôn lấy bản mới nhất khi có mạng; chỉ dùng bản đã lưu khi mất mạng.
// Sửa xong file nào thì không cần đổi gì ở đây. Chỉ tăng VERSION nếu thêm/bớt file trong PRECACHE.
const VERSION = "v2";
const CACHE = `giang-${VERSION}`;
const PRECACHE = [
  "./", "./manifest.webmanifest", "./icons/home-192.png",
  "./chi-tieu/", "./chi-tieu/manifest.webmanifest", "./icons/chi-tieu-192.png",
  "./ngay-quan-trong/", "./ngay-quan-trong/manifest.webmanifest", "./icons/ngay-quan-trong-192.png",
];

self.addEventListener("install", (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(PRECACHE)).then(() => self.skipWaiting()));
});

self.addEventListener("activate", (e) => {
  e.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

const save = (req, res) => {
  if (res.ok || res.type === "opaque") {
    const copy = res.clone();
    caches.open(CACHE).then((c) => c.put(req, copy));
  }
  return res;
};

self.addEventListener("fetch", (e) => {
  const req = e.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);
  const scope = new URL(self.registration.scope);
  const own = url.origin === scope.origin && url.pathname.startsWith(scope.pathname);
  const lib = url.hostname === "cdn.jsdelivr.net";
  // Không đụng tới Supabase, thời tiết, Render... để dữ liệu luôn mới
  if (!own && !lib) return;

  if (lib) {
    // Thư viện: dùng bản đã lưu cho nhanh, đồng thời tải bản mới ở nền
    e.respondWith(caches.match(req).then((hit) => {
      const net = fetch(req).then((res) => save(req, res)).catch(() => hit);
      return hit || net;
    }));
    return;
  }

  // Trang và file của mình: ưu tiên mạng, mất mạng thì dùng bản đã lưu
  e.respondWith(
    fetch(req).then((res) => save(req, res)).catch(() =>
      caches.match(req, { ignoreSearch: true }).then((hit) => hit || Response.error())
    )
  );
});
