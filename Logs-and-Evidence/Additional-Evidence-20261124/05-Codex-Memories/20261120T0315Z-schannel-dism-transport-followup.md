# DISM source error versus TLS/HTTP3 follow-up

## Evidence

- Existing DISM evidence is content-local: exact ISO `E:\sources\install.wim:6` RestoreHealth reached 100% with `/LimitAccess` and still returned `0x800F0915`; fresh ScanHealth reported four missing `.9750` EnterpriseClientSync catalogs plus two `.1746` reverse-delta payloads. This test did not use TLS or HTTP, so it eliminates TLS as the cause of that failed repair attempt.
- Schannel audit found modern TLS 1.2/1.3 functioning, no proxy, and remote CDN hostname mismatch only on the delivery endpoints. No Schannel change is justified for the DISM source error.
- HTTP/3 is enabled at HTTP.sys (`EnableHttp3=1`, `EnableAltSvc=1`) and MsQuic is running. .NET exact HTTP/3 to `www.google.com` returned HTTP 200/version 3.0. Microsoft returned an endpoint-specific TLS InternalError; Cloudflare timed out. curl and aria2c do not advertise HTTP/3.

## Recommendation

Do not change TLS, Schannel, HTTP/3, or MsQuic to fix DISM. Obtain the exact Microsoft-serviced `.1746` reverse-delta streams and four `.9750` CAT/MUM pairs, verify hashes/layout, then run one controlled RestoreHealth and ScanHealth. Review SSL 3.0/DTLS 1.0 and the custom cipher list only as a separate security-hardening task.
