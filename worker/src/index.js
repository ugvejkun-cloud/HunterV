const MAX_PAYLOAD_BYTES = 262144; // 256 KB
const GITHUB_REPO = "ugvejkun-cloud/HunterV";
const BASE_HEADERS = {
	"Content-Type": "application/json; charset=utf-8",
	"Cache-Control": "no-store, no-cache, must-revalidate",
	"Access-Control-Allow-Origin": "*",
	"Access-Control-Allow-Methods": "GET, POST, OPTIONS",
	"Access-Control-Allow-Headers": "Content-Type, X-Hunter-Client",
};

function jsonResponse(data, status = 200) {
	return new Response(JSON.stringify(data), {
		status,
		headers: BASE_HEADERS,
	});
}

function normalizeName(name) {
	return String(name || "").trim().slice(0, 64);
}

function makeAccountKey(name, uid) {
	const numUid = Number(uid) || 0;
	if (numUid > 0) {
		return `uid:${Math.floor(numUid)}`;
	}
	return `name:${normalizeName(name).toLowerCase()}`;
}

async function fetchLatestScript() {
	let ref = "main";
	try {
		const commitRes = await fetch(`https://api.github.com/repos/${GITHUB_REPO}/commits/main`, {
			headers: {
				"User-Agent": "HunterDLS-Worker/1.0",
				Accept: "application/vnd.github+json",
			},
			cf: { cacheTtl: 0, cacheEverything: false },
		});
		if (commitRes.ok) {
			const commitData = await commitRes.json();
			if (commitData && typeof commitData.sha === "string" && commitData.sha.length >= 7) {
				ref = commitData.sha;
			}
		}
	} catch {}

	const rawUrl = `https://raw.githubusercontent.com/${GITHUB_REPO}/${ref}/hunterV.lua`;
	const rawRes = await fetch(rawUrl, {
		headers: { "User-Agent": "HunterDLS-Worker/1.0" },
		cf: { cacheTtl: 0, cacheEverything: false },
	});
	if (!rawRes.ok) {
		return { ok: false, status: rawRes.status, ref };
	}
	const text = await rawRes.text();
	return { ok: true, text, ref };
}

export default {
	async fetch(request, env) {
		if (request.method === "OPTIONS") {
			return new Response(null, { status: 204, headers: BASE_HEADERS });
		}

		const url = new URL(request.url);
		const path = url.pathname;

		try {
			if (request.method === "GET" && (path === "/health" || path === "/")) {
				return jsonResponse({ ok: true, service: "hunterdls-cfg" });
			}

			if (request.method === "GET" && (path === "/script" || path === "/hunterV.lua")) {
				const res = await fetchLatestScript();
				if (!res.ok) {
					return jsonResponse({ ok: false, error: "upstream_failed", status: res.status }, 502);
				}
				return new Response(res.text, {
					status: 200,
					headers: {
						"Content-Type": "text/plain; charset=utf-8",
						"Cache-Control": "no-store, no-cache, must-revalidate",
						"Access-Control-Allow-Origin": "*",
						"X-Hunter-Ref": res.ref,
					},
				});
			}

			if (request.method === "GET" && (path === "/config" || path.startsWith("/config/"))) {
				let ownerName = normalizeName(url.searchParams.get("name"));
				if (!ownerName && path.startsWith("/config/")) {
					ownerName = normalizeName(decodeURIComponent(path.slice("/config/".length)));
				}
				const uid = Math.floor(Number(url.searchParams.get("uid")) || 0);

				if (!ownerName && uid <= 0) {
					return jsonResponse({ ok: false, error: "missing_identity" }, 400);
				}

				const row = await env.DB.prepare(
					`SELECT account_key, owner_name, owner_user_id, saved_at, write_seq, payload, updated_at
					 FROM configs
					 WHERE (owner_user_id = ?1 AND ?1 > 0)
					    OR (lower(owner_name) = lower(?2) AND ?2 != '')
					 ORDER BY updated_at DESC
					 LIMIT 1`
				)
					.bind(uid, ownerName)
					.first();

				if (!row) {
					return jsonResponse({ ok: false, error: "not_found" }, 404);
				}

				return jsonResponse({
					ok: true,
					accountKey: row.account_key,
					ownerName: row.owner_name,
					ownerUserId: row.owner_user_id,
					savedAt: row.saved_at,
					writeSeq: row.write_seq,
					updatedAt: row.updated_at,
					payload: row.payload,
				});
			}

			if (request.method === "POST" && path === "/config") {
				const rawBody = await request.text();
				if (!rawBody || rawBody.length > MAX_PAYLOAD_BYTES + 4096) {
					return jsonResponse({ ok: false, error: "payload_too_large" }, 413);
				}

				let body;
				try {
					body = JSON.parse(rawBody);
				} catch {
					return jsonResponse({ ok: false, error: "invalid_json" }, 400);
				}

				const ownerName = normalizeName(body.ownerName);
				const ownerUserId = Math.max(0, Math.floor(Number(body.ownerUserId) || 0));
				if (!ownerName && ownerUserId <= 0) {
					return jsonResponse({ ok: false, error: "missing_identity" }, 400);
				}

				let payloadStr = "";
				let parsedCfg = null;
				if (typeof body.payload === "string") {
					payloadStr = body.payload;
					try {
						parsedCfg = JSON.parse(payloadStr);
					} catch {
						return jsonResponse({ ok: false, error: "invalid_config_json" }, 400);
					}
				} else if (body.payload && typeof body.payload === "object") {
					parsedCfg = body.payload;
					payloadStr = JSON.stringify(parsedCfg);
				} else {
					return jsonResponse({ ok: false, error: "missing_payload" }, 400);
				}

				if (payloadStr.length > MAX_PAYLOAD_BYTES) {
					return jsonResponse({ ok: false, error: "config_too_large" }, 413);
				}
				if (!parsedCfg || (typeof parsedCfg.Modules !== "object" && typeof parsedCfg.HUD !== "object" && parsedCfg.Lang == null)) {
					return jsonResponse({ ok: false, error: "invalid_config_shape" }, 400);
				}

				const accountKey = makeAccountKey(ownerName, ownerUserId);
				const savedAt = Math.floor(Number(body.savedAt) || Number(parsedCfg.SavedAt) || Date.now() / 1000);
				const writeSeq = Math.floor(Number(body.writeSeq) || Number(parsedCfg.WriteSeq) || 1);
				const updatedAt = Date.now();

				await env.DB.prepare(
					`INSERT INTO configs (account_key, owner_name, owner_user_id, saved_at, write_seq, payload, updated_at)
					 VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7)
					 ON CONFLICT(account_key) DO UPDATE SET
					   owner_name = excluded.owner_name,
					   owner_user_id = excluded.owner_user_id,
					   saved_at = excluded.saved_at,
					   write_seq = excluded.write_seq,
					   payload = excluded.payload,
					   updated_at = excluded.updated_at`
				)
					.bind(accountKey, ownerName || `uid_${ownerUserId}`, ownerUserId, savedAt, writeSeq, payloadStr, updatedAt)
					.run();

				console.log(JSON.stringify({ event: "config_saved", accountKey, ownerName, ownerUserId, bytes: payloadStr.length }));

				return jsonResponse({
					ok: true,
					accountKey,
					ownerName,
					ownerUserId,
					savedAt,
					writeSeq,
					updatedAt,
				});
			}

			return jsonResponse({ ok: false, error: "not_found" }, 404);
		} catch (err) {
			console.error(JSON.stringify({ event: "worker_error", path, error: err instanceof Error ? err.message : String(err) }));
			return jsonResponse({ ok: false, error: "internal_error" }, 500);
		}
	},
};
