#!/usr/bin/env python3
"""Read-only Play + App Store Connect state for com.roidnet.nclexrn.
Prints presence/products only; never writes, never prints secrets."""
import json, os, sys, time
import requests

PKG = "com.roidnet.nclexrn"

def play():
    raw = os.environ.get("PLAY_SA_JSON", "").strip()
    if not raw:
        print("PLAY secret empty/missing"); return
    try:
        from google.oauth2 import service_account
        from google.auth.transport.requests import Request
        creds = service_account.Credentials.from_service_account_info(
            json.loads(raw), scopes=["https://www.googleapis.com/auth/androidpublisher"])
        creds.refresh(Request())
        r = requests.get(
            f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}",
            headers={"Authorization": f"Bearer {creds.token}"}, timeout=60)
        print("PLAY app", r.status_code, r.text[:300])
        r = requests.get(
            f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}/subscriptions",
            headers={"Authorization": f"Bearer {creds.token}"}, timeout=60)
        print("PLAY subscriptions", r.status_code, r.text[:500])
        r = requests.get(
            f"https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}/inappproducts",
            headers={"Authorization": f"Bearer {creds.token}"}, timeout=60)
        print("PLAY inappproducts", r.status_code, r.text[:500])
    except Exception as e:
        print("PLAY error", type(e).__name__, str(e)[:300])

def asc():
    key = os.environ.get("ASC_KEY_P8", "").strip()
    if not key:
        print("ASC secret empty/missing"); return
    try:
        import jwt
        now = int(time.time())
        token = jwt.encode(
            {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 600,
             "aud": "appstoreconnect-v1"},
            key, algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"]})
        r = requests.get(
            "https://api.appstoreconnect.apple.com/v1/apps",
            params={"filter[bundleId]": PKG},
            headers={"Authorization": f"Bearer {token}"}, timeout=60)
        print("ASC apps", r.status_code, r.text[:500])
    except Exception as e:
        print("ASC error", type(e).__name__, str(e)[:300])

if __name__ == "__main__":
    play(); asc()
