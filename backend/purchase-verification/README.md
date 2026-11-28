# APP-003 purchase verification

The service uses Google Android Publisher credentials scoped to com.englishbd.videocompressor to verify and acknowledge video_compressor_pro_lifetime purchases. It signs installation-bound Ed25519 grants. Configure VC_SIGNING_PKCS8_BASE64 in the deployment secret store and provide the client with VC_VERIFY_URL and VC_GRANT_PUBLIC_KEY. Run npm ci and npm test. Production needs authenticated Google Play access, a deployed HTTPS endpoint, rate limiting and license-tester verification.
