"""App Store Connect: build durumunu göster ve TestFlight dahili testini hazırla.

- Son build'leri ve işlenme durumlarını listeler.
- İşlenmiş build'lerde şifreleme sorusunu "standart dışı şifreleme yok" olarak cevaplar.
- "Ben" adında, tüm build'lere erişimi olan bir dahili test grubu oluşturur.
- App Store Connect kullanıcılarını bu gruba test kullanıcısı olarak ekler.
E-posta adresleri log'a yazılmaz.
"""
import base64, json, os, re, sys, textwrap, time
import urllib.request, urllib.error

import jwt  # PyJWT

API = "https://api.appstoreconnect.apple.com/v1"
BUNDLE_ID = os.environ.get("BUNDLE_ID", "com.hsnkhvc.realquest")
GROUP_NAME = "Ben"


def load_key():
    raw = os.environ["ASC_KEY_P8"]

    def body_of(text):
        text = text.replace("\\n", "\n")
        text = re.sub(r"-*\s*(BEGIN|END)\s+(EC\s+)?PRIVATE\s+KEY\s*-*", " ", text, flags=re.I)
        return re.sub(r"[^A-Za-z0-9+/=]", "", text)

    body = body_of(raw)
    der = base64.b64decode(body + "=" * (-len(body) % 4))
    if der[:1] != b"\x30":
        body = body_of(der.decode("utf-8"))
        der = base64.b64decode(body + "=" * (-len(body) % 4))
    b64 = base64.b64encode(der).decode()
    return "-----BEGIN PRIVATE KEY-----\n" + "\n".join(textwrap.wrap(b64, 64)) + "\n-----END PRIVATE KEY-----\n"


KEY = load_key()


def token():
    now = int(time.time())
    return jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 900, "aud": "appstoreconnect-v1"},
        KEY, algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"},
    )


def call(method, path, body=None):
    url = path if path.startswith("http") else API + path
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={
        "Authorization": f"Bearer {token()}",
        "Content-Type": "application/json",
    })
    try:
        with urllib.request.urlopen(req) as resp:
            text = resp.read().decode()
            return resp.status, (json.loads(text) if text else {})
    except urllib.error.HTTPError as e:
        text = e.read().decode()
        try:
            return e.code, json.loads(text)
        except ValueError:
            return e.code, {"raw": text}


def errors_of(payload):
    return "; ".join(f"{e.get('title')}: {e.get('detail')}" for e in payload.get("errors", [])) or str(payload)[:300]


def summary(line):
    print(line)
    path = os.environ.get("GITHUB_STEP_SUMMARY")
    if path:
        with open(path, "a") as f:
            f.write(line + "\n")


def main():
    status, apps = call("GET", f"/apps?filter[bundleId]={BUNDLE_ID}")
    if status != 200 or not apps.get("data"):
        summary(f"::error::App Store Connect'te {BUNDLE_ID} uygulaması bulunamadı ({status}): {errors_of(apps)}")
        sys.exit(1)
    app = apps["data"][0]
    app_id = app["id"]
    summary(f"## {app['attributes'].get('name')} ({BUNDLE_ID})\n")

    # Build'ler
    status, builds = call("GET", f"/builds?filter[app]={app_id}&sort=-uploadedDate&limit=10")
    if status != 200:
        summary(f"::error::Build listesi alınamadı: {errors_of(builds)}")
        sys.exit(1)
    if not builds["data"]:
        summary("Henüz hiç build görünmüyor. Yükleme yeni yapıldıysa birkaç dakika sonra tekrar çalıştır.")
    summary("| Build | Yüklenme | İşlenme | Şifreleme | TestFlight durumu |\n|---|---|---|---|---|")
    valid_builds = []
    for b in builds["data"]:
        a = b["attributes"]
        enc = a.get("usesNonExemptEncryption")
        if a.get("processingState") == "VALID" and enc is None:
            s, r = call("PATCH", f"/builds/{b['id']}", {"data": {
                "type": "builds", "id": b["id"], "attributes": {"usesNonExemptEncryption": False}}})
            enc = False if s == 200 else f"cevaplanamadı ({errors_of(r)})"
        _, detail = call("GET", f"/builds/{b['id']}/buildBetaDetail")
        beta_state = detail.get("data", {}).get("attributes", {}).get("internalBuildState", "?")
        summary(f"| {a.get('version')} | {a.get('uploadedDate', '')[:16]} | {a.get('processingState')} "
                f"| {'yok' if enc is False else enc} | {beta_state} |")
        if a.get("processingState") == "VALID" and not a.get("expired"):
            valid_builds.append(b["id"])
    summary("")

    # Dahili test grubu
    _, groups = call("GET", f"/apps/{app_id}/betaGroups?limit=50")
    group = next((g for g in groups.get("data", [])
                  if g["attributes"].get("isInternalGroup") and g["attributes"].get("name") == GROUP_NAME), None)
    if group is None:
        s, r = call("POST", "/betaGroups", {"data": {
            "type": "betaGroups",
            "attributes": {"name": GROUP_NAME, "isInternalGroup": True, "hasAccessToAllBuilds": True},
            "relationships": {"app": {"data": {"type": "apps", "id": app_id}}}}})
        if s not in (200, 201):
            summary(f"::error::Dahili test grubu oluşturulamadı: {errors_of(r)}")
            sys.exit(1)
        group = r["data"]
        summary(f"Dahili test grubu **{GROUP_NAME}** oluşturuldu (tüm build'lere erişimli).")
    else:
        summary(f"Dahili test grubu **{GROUP_NAME}** zaten var.")
    group_id = group["id"]

    if not group["attributes"].get("hasAccessToAllBuilds") and valid_builds:
        s, r = call("POST", f"/betaGroups/{group_id}/relationships/builds",
                    {"data": [{"type": "builds", "id": bid} for bid in valid_builds]})
        summary("Build'ler gruba eklendi." if s in (200, 204) else f"Build'ler gruba eklenemedi: {errors_of(r)}")

    # Test kullanıcıları
    _, testers = call("GET", f"/betaGroups/{group_id}/betaTesters?limit=200")
    existing = {t["attributes"].get("email", "").lower() for t in testers.get("data", [])}
    s, users = call("GET", "/users?limit=200")
    if s != 200:
        summary(f"::warning::Kullanıcı listesi okunamadı ({errors_of(users)}). Kendini gruba elle ekle.")
        return
    added = 0
    for u in users["data"]:
        ua = u["attributes"]
        email = (ua.get("username") or "").lower()
        if not email or email in existing:
            continue
        s, r = call("POST", "/betaTesters", {"data": {
            "type": "betaTesters",
            "attributes": {"email": email, "firstName": ua.get("firstName") or "", "lastName": ua.get("lastName") or ""},
            "relationships": {"betaGroups": {"data": [{"type": "betaGroups", "id": group_id}]}}}})
        if s in (200, 201):
            added += 1
        else:
            summary(f"::warning::Bir kullanıcı eklenemedi: {errors_of(r)}")
    summary(f"Grupta {len(existing) + added} test kullanıcısı var ({added} yeni eklendi).")
    summary("\nBuild durumu **READY_FOR_BETA_TESTING / IN_BETA_TESTING** olunca iPad'deki TestFlight uygulamasında görünür.")


if __name__ == "__main__":
    main()
