const RELEASE_PREFIX = "https://github.com/hac0demon/alpaquita-v1forge/releases/download/";

export default {
	async fetch(request, env) {
		const url = new URL(request.url);
		if (request.method !== "GET" && request.method !== "HEAD") {
			return new Response("Method not allowed", { status: 405, headers: { Allow: "GET, HEAD" } });
		}

		const pathname = decodeURIComponent(url.pathname);
		if (pathname === "/" || pathname === "") {
			const repository = new URL("/portable", url).href;
			const key = new URL("/keys/main-6a4df669.rsa.pub", env.METADATA_BASE).href;
			return new Response(`Alpaquita x86-64-v1 APK repository\n\nAdd this repository to /etc/apk/repositories:\n${repository}\n\nInstall the repository key:\n${key}\n`, {
				headers: { "Content-Type": "text/plain; charset=utf-8" },
			});
		}
		if (pathname.endsWith(".apk")) {
			const mapUrl = new URL("/pool-map.json", env.METADATA_BASE);
			const mapResponse = await fetch(mapUrl, { cf: { cacheTtl: 60, cacheEverything: true } });
			if (!mapResponse.ok) return new Response("Package map unavailable", { status: 502 });

			const map = await mapResponse.json();
			const asset = map[pathname.replace(/^\/+/, "")];
			if (typeof asset !== "string" || !asset.startsWith(RELEASE_PREFIX)) {
				return new Response("Package not found", { status: 404 });
			}
			return Response.redirect(asset, 302);
		}

		const metadataUrl = new URL(`${pathname}${url.search}`, env.METADATA_BASE);
		return fetch(new Request(metadataUrl, request));
	},
};
