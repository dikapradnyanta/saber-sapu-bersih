'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"assets/AssetManifest.bin": "065371a3bce82da3e7b1700b00ad11e0",
"assets/AssetManifest.bin.json": "6dbf4c34ba5f4a59c09c4b5d4ee7d74e",
"assets/AssetManifest.json": "2fc9355fe77c240e270a2abcff2fa3aa",
"assets/assets/fonts/FiraCode-400.ttf": "15f3e9007f0da5f8f5d9237c932ab4aa",
"assets/assets/fonts/FiraCode-500.ttf": "c818fbed252ff0aabbc009432e1f26e7",
"assets/assets/fonts/OFL-FiraCode.txt": "f0ebc504431fe1c417f323dbe4378fbe",
"assets/assets/fonts/OFL-PlusJakartaSans.txt": "fead6197834e8a8ecaa485005fe06b02",
"assets/assets/fonts/PlusJakartaSans-400.ttf": "a18364159aa75f3023f140c6ec0cafc9",
"assets/assets/fonts/PlusJakartaSans-500.ttf": "78e6446049cb822aaa4cd59874ec8a5f",
"assets/assets/fonts/PlusJakartaSans-600.ttf": "61b8e37d13de39e036d27a4162e8e0f7",
"assets/assets/fonts/PlusJakartaSans-700.ttf": "cfaa24451dc0445a96d1c3a03c399e53",
"assets/assets/img/saber_icon.png": "7483556a4cc9a178d58e882d1ce955ec",
"assets/assets/img/saber_icon.svg": "8d64b4d712760134ac657ee5231fc008",
"assets/assets/img/saber_icon_white.png": "ec7de925d0059223a2b9e20caccfbe71",
"assets/assets/img/saber_onboard_points.svg": "3be7457c6e5376328cec39ae82a61c96",
"assets/assets/img/saber_onboard_report.svg": "9968caecfd008ede04b4cf1c98bf75e6",
"assets/assets/img/saber_onboard_track.svg": "3406054ee871b028c5f37d5e90890d5b",
"assets/assets/img/saber_splash_bg.jpg": "0cebaab7542bbaa73f5fea9aa2d9c121",
"assets/assets/img/saber_splash_botanical.svg": "119b0ef7d75094e8c89afbcd6cfd9d9d",
"assets/assets/img/saber_svc_map.svg": "196ddc111e82d6dbeef12560cf2ed760",
"assets/assets/img/saber_svc_points.svg": "e65e8f62070e116466a142c5dce60767",
"assets/assets/img/saber_svc_report.svg": "81fe6e535aa5eb8d27d969af7e46f69b",
"assets/FontManifest.json": "5783752f230229571ba407031baa15c7",
"assets/fonts/MaterialIcons-Regular.otf": "2bf06ce697a92bd47e988b083c84355e",
"assets/NOTICES": "bfba01a322934d40b60a87a65f154bf4",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
"assets/packages/flutter_map/lib/assets/flutter_map_logo.png": "208d63cc917af9713fc9572bd5c09362",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"canvaskit/canvaskit.js": "728b2d477d9b8c14593d4f9b82b484f3",
"canvaskit/canvaskit.js.symbols": "bdcd3835edf8586b6d6edfce8749fb77",
"canvaskit/canvaskit.wasm": "7a3f4ae7d65fc1de6a6e7ddd3224bc93",
"canvaskit/chromium/canvaskit.js": "8191e843020c832c9cf8852a4b909d4c",
"canvaskit/chromium/canvaskit.js.symbols": "b61b5f4673c9698029fa0a746a9ad581",
"canvaskit/chromium/canvaskit.wasm": "f504de372e31c8031018a9ec0a9ef5f0",
"canvaskit/skwasm.js": "ea559890a088fe28b4ddf70e17e60052",
"canvaskit/skwasm.js.symbols": "e72c79950c8a8483d826a7f0560573a1",
"canvaskit/skwasm.wasm": "39dd80367a4e71582d234948adc521c0",
"favicon.png": "3f28af1684d960c1d6ecad4bd3d5e6e2",
"flutter.js": "83d881c1dbb6d6bcd6b42e274605b69c",
"flutter_bootstrap.js": "7df62e40e6f4ce257f63c155c4224173",
"icons/Icon-192.png": "cb53b7cec4f68afe0d22f80773c5746f",
"icons/Icon-512.png": "c938ed03d06414959a65e56b430e2d50",
"icons/Icon-maskable-192.png": "ad6ccbdf376e827f6c1fb283301e0696",
"icons/Icon-maskable-512.png": "9e2ac439484d066d2091eb2e03a86032",
"index.html": "1ece7267b58cc25562412d0b0bce7c1d",
"/": "1ece7267b58cc25562412d0b0bce7c1d",
"main.dart.js": "4b94b49beb43767b284fe8a628e41781",
"manifest.json": "bd47164d9bd4fc3cf54b49a40f4a67e7",
"version.json": "1e557b8a9fcdf3a3069c39146f399c78"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
