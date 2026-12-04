# Store Release & Production Deployment Guide (v2.15.0)

## 1. Free TURN Relay (Recommended for Mobile 4G/5G Calls)
1. Create a free Cloudflare account and enable **Cloudflare Calls TURN** (1 TB/month free).
2. Create a TURN Key ID + API Token in the Cloudflare dashboard.
3. Set the secrets in Supabase and deploy the `turn-credentials` Edge Function:
   ```bash
   supabase secrets set CLOUDFLARE_TURN_KEY_ID=<your-key-id>
   supabase secrets set CLOUDFLARE_TURN_API_TOKEN=<your-api-token>
   supabase functions deploy turn-credentials
   ```
   Both Android and Windows automatically fetch short-lived (1-hour) TURN credentials from `/functions/v1/turn-credentials` before falling back to STUN.

## 2. Microsoft Store (Windows — Free Individual Developer Account)
1. Register for free ($0) at https://storedeveloper.microsoft.com/ and reserve your app name in Partner Center.
2. Copy your **Package/Identity/Name** and **Package/Identity/Publisher** from Partner Center -> Product Identity.
3. Build the unpacked Electron app and pack the MSIX:
   ```powershell
   cd windows
   npm install
   npm run build
   .\build_msix.ps1 -StoreIdentityName "<IdentityName>" -StorePublisherCN "CN=<PublisherGUID>"
   ```
4. Upload `dist\SangamMessenger-x64.msix` to Partner Center (Microsoft signs Store packages automatically; no paid code-signing certificate is required).

## 3. Google Play Store (Android AAB)
1. Build a signed Android App Bundle:
   ```bash
   ./gradlew bundleRelease
   ```
2. Upload `app/build/outputs/bundle/release/app-release.aab` to Google Play Console.
3. Host `docs/PRIVACY_POLICY.html` on GitHub Pages (already published via `Sangam-Messenger-Updates`) and link it in Play Console -> App content -> Privacy policy.

## 4. Automated Verification Before Flipping `ENCRYPTION_VERIFIED`
- Every push runs `.github/workflows/ci.yml`, including `tests/independent_interop.py` against `python-axolotl`.
- Keep `ENCRYPTION_VERIFIED = false` until you have reviewed a green CI run of `independent-signal-interop` and completed all remaining items in `docs/ENCRYPTION_STATUS.md`.
