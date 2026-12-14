# OWASP cheat sheet index

Map of surfaces to [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/) sheets. Names below omit the `_Cheat_Sheet` suffix: `Forgot_Password` is `Forgot_Password_Cheat_Sheet`. Fetch `https://raw.githubusercontent.com/OWASP/CheatSheetSeries/master/cheatsheets/<Name>_Cheat_Sheet.md`, cite `https://cheatsheetseries.owasp.org/cheatsheets/<Name>_Cheat_Sheet.html`.

**Hints** are paraphrased pointers for triage, not authoritative guidance. Confirm each one in the sheet before you cite it. **Ask** lists the questions a design should be able to answer.

Snapshot: OWASP/CheatSheetSeries `master` @ `83c625b` (2026-12).

---

## Design & process (any security-critical feature)

| Sheets | Hints | Ask |
|---|---|---|
| `Threat_Modeling`, `Attack_Surface_Analysis`, `Abuse_Case`, `Secure_Product_Design` | Model data flows and trust boundaries before you build. Write abuse cases next to use cases. Secure defaults, least privilege, defence in depth. | What are the trust boundaries? Who is the attacker, and what do they want? |
| `Business_Logic_Security` | Flaws in workflow order, limits, and state transitions (skipping steps, negative quantities, races, replays). Scanners miss them. | Can steps be skipped, repeated, reordered, or raced? |
| `Secure_Application_Development`, `Secure_Code_Review`, `Security_Terminology` | General SDLC checklists and shared vocabulary. | Is there a security review gate? |
| `Legacy_Application_Management`, `Virtual_Patching`, `Vulnerability_Disclosure` | Inventory, isolation, and compensating controls for legacy code. WAF-style virtual patches buy time. Publish `security.txt` and a disclosure process. | How are reported vulnerabilities received and triaged? |

## Authentication & identity

| Sheets | Hints | Ask |
|---|---|---|
| `Authentication`, `Authentication_Patterns` | Generic error messages ("invalid username or password"). Use the same response time for existing and unknown users. Require re-authentication for sensitive actions. Length-based password policy, no composition rules, no forced rotation. | Is user enumeration possible via login, register, or reset? |
| `Password_Storage` | Argon2id (or scrypt, bcrypt, PBKDF2 as fallbacks) with tuned work factors. Unique salt per user, optional pepper. Plan for hash upgrades. | Which algorithm and parameters? How are hashes migrated? |
| `Forgot_Password`, `Choosing_and_Using_Security_Questions` | Single-use, time-limited, high-entropy reset tokens. Identical response whether or not the account exists. Invalidate sessions after a reset. Avoid security questions. | Does the reset token expire and leak nowhere (Referer, logs)? |
| `Multifactor_Authentication`, `Passkey_Security` | Prefer phishing-resistant factors (WebAuthn/passkeys) over SMS. Recovery flows are the weak point. Re-prompt MFA on factor changes. | How does account recovery bypass MFA? |
| `Credential_Stuffing_Prevention`, `Bot_Management_and_Anti-Automation` | MFA, rate limiting per account and per IP, breached-password checks, device fingerprinting, CAPTCHA as a last layer. | What stops an attacker from replaying 1M leaked credentials? |
| `OAuth2`, `SAML_Security`, `JAAS` | OAuth: authorization code + PKCE, exact redirect URI matching, `state`/nonce, no implicit flow, minimal scopes. SAML: validate signatures over the asserted element (XML signature wrapping), audience, timestamps, replay. | Is the redirect URI matched exactly? Is the token audience checked? |
| `JSON_Web_Token` | Pin the algorithm (reject `none` and alg confusion). Validate `iss`, `aud`, `exp`. Keep tokens short-lived. Revocation needs a denylist. Avoid storing JWTs in localStorage. | How is a JWT revoked before it expires? |
| `Email_Validation_and_Verification` | Verify ownership before you trust the address. Watch Unicode/normalisation and plus-addressing when you use email as an identity key. | Can an unverified email claim an existing account? |
| `Identity_Propagation_Patterns`, `Workload_Identity_Federation` | Propagate end-user identity across services in signed tokens, not headers a caller can forge. Use federated short-lived workload credentials instead of static keys. | Does a downstream service trust an `X-User-Id` header? |

## Sessions & browser state

| Sheets | Hints | Ask |
|---|---|---|
| `Session_Management` | High-entropy IDs. Regenerate on login and privilege change. Idle and absolute timeouts. Invalidate server-side on logout. Cookie flags `Secure`, `HttpOnly`, `SameSite`, plus `__Host-` prefix. | Is the session ID rotated at login? |
| `Cookie_Theft_Mitigation` | Detect stolen session cookies by binding to client signals (IP/UA drift) and step up or revoke on anomalies. | What happens when a session cookie is used from a new device? |
| `Cross-Site_Request_Forgery_Prevention` | Synchronizer or double-submit-signed tokens, `SameSite` cookies, check `Origin`/`Sec-Fetch-Site`. Never change state over GET. | Do cookie-authenticated state-changing endpoints have CSRF protection? |
| `Transaction_Authorization` | Confirm sensitive transactions out of band (what you see is what you sign). Bind the confirmation to the transaction data. | Can the confirmed amount or recipient be changed after confirmation? |

## Authorization & access control

| Sheets | Hints | Ask |
|---|---|---|
| `Authorization`, `Access_Control`, `Authorization_Patterns` | Deny by default. Check on every request, server-side, per object. Prefer ABAC/ReBAC over scattered role checks. Centralise enforcement. | Where is the single enforcement point? |
| `Insecure_Direct_Object_Reference_Prevention` | Check object ownership on every access. Random IDs alone are not access control. | Can user A fetch user B's resource by changing an ID? |
| `Mass_Assignment` | Allowlist bindable fields with explicit DTOs/schemas. Never bind request bodies directly to ORM models. | Can a client set `is_admin`, `owner_id`, or `tenant_id`? |
| `Multi_Tenant_Security` | Enforce tenant isolation at the data layer (row-level security, scoped queries). Keep caches, queues, and storage keys tenant-scoped. | What guarantees a query can never cross tenants? |
| `Authorization_Decisions_And_Output_Handling`, `Authorization_Policy_And_Data_Distribution` | Filter the response fields to what the caller may see (not only the endpoint). Keep policy data consistent across services. | Do list and search endpoints filter per object? |
| `Authorization_Regression_Testing`, `Authorization_Testing_Automation` | Build a role × resource × action matrix and test it automatically in CI. | Is there a test that fails when a permission check is removed? |

## Input, output & injection

| Sheets | Hints | Ask |
|---|---|---|
| `Input_Validation`, `Bean_Validation` | Allowlist validation of syntax and semantics on the server. Normalise before you validate. Validation complements output encoding and parameterisation; it does not replace them. | Is every field validated by type, length, and range server-side? |
| `Injection_Prevention`, `Injection_Prevention_in_Java`, `SQL_Injection_Prevention`, `Query_Parameterization`, `NoSQL_Security`, `LDAP_Injection_Prevention`, `XPath_Injection_Prevention` | Parameterised queries and safe APIs. Never concatenate untrusted data into interpreters. Watch dynamic identifiers (ORDER BY, column names) and NoSQL operator injection (`$where`, `$ne`). | Is any query built with string formatting? |
| `OS_Command_Injection_Defense` | Avoid the shell. Pass argument arrays, allowlist commands and arguments, and use `--` before user args. | Does any user value reach `subprocess` with `shell=True`? |
| `Server_Side_Template_Injection_Prevention` | Never compile templates from user input. Use logic-less or sandboxed engines. | Can a user control template source (e.g. email templates)? |
| `Cross_Site_Scripting_Prevention`, `DOM_based_XSS_Prevention`, `XSS_Filter_Evasion`, `DOM_Clobbering_Prevention` | Context-aware output encoding (HTML, attribute, JS, URL, CSS). Use safe sinks (`textContent`). Sanitise HTML with a vetted library. Filters are bypassable. | Where is user content rendered as HTML or in a JS context? |
| `Prototype_Pollution_Prevention` | Avoid merging untrusted objects deeply. Use `Object.create(null)`/`Map`, freeze prototypes, and reject `__proto__`/`constructor` keys. | Is user JSON deep-merged into config objects? |
| `Deserialization` | Never deserialise untrusted data with native formats (pickle, Java serialisation, YAML full load). Use data-only formats with schemas. | Is pickle or `yaml.load` used on external input? |
| `XML_External_Entity_Prevention`, `XML_Security` | Disable DTDs and external entities in every parser. Watch for entity expansion (billion laughs). | Which XML parser is used, and is DTD processing disabled? |
| `Unvalidated_Redirects_and_Forwards` | Allowlist redirect targets or use IDs mapped to URLs. Avoid raw `?next=` URLs. | Can `?next=` send users off-site? |
| `Error_Handling` | Generic error responses, detailed logs server-side. No stack traces or SQL errors to clients. Global exception handler. | What does a 500 reveal? |

## Files, documents & outbound requests

| Sheets | Hints | Ask |
|---|---|---|
| `File_Upload` | Allowlist extensions and validate content type by magic bytes. Generate server-side names. Store outside the webroot (or in object storage). Enforce size limits. Scan for malware. Serve with `Content-Disposition: attachment`. | Can an upload be executed, overwrite a file, or be served inline as HTML/SVG? |
| `Path_Traversal_Prevention` | Avoid user-controlled paths. Canonicalise and verify the result stays under the base dir. Map IDs to paths. | Does any path join include user input? |
| `Server_Side_Request_Forgery_Prevention` | Allowlist destinations. Block internal ranges and cloud metadata (169.254.169.254). Resolve DNS and check before connecting (rebinding). Disable redirects. | Does the server fetch user-supplied URLs (webhooks, previews, imports)? |
| `Server_Side_Document_and_Media_Rendering` | PDF/image/office converters (ImageMagick, headless browsers, LibreOffice) enable SSRF, LFI, and RCE. Sandbox them, disable network access, and enforce resource limits. | Are user documents rendered or converted server-side? |

## APIs & transports

| Sheets | Hints | Ask |
|---|---|---|
| `REST_Security`, `REST_Assessment`, `Web_Service_Security` | HTTPS only. Authenticate every endpoint. Enforce methods. Validate content types. No sensitive data in URLs. Set security headers. Return correct status codes. | Are any endpoints unauthenticated by accident? |
| `GraphQL` | Limit depth, complexity, and amount. Disable introspection in prod. Authorise per field/resolver. Watch batching abuse. | Can one query fetch the whole graph? |
| `gRPC_Security`, `WebSocket_Security` | gRPC: mTLS, per-method auth, message size limits. WebSocket: check `Origin` on the handshake, authenticate the connection, authorise each message, rate-limit. | Is authorisation re-checked per message? |
| `Webhook_Security` | Verify HMAC signatures with constant-time compare, check timestamps to stop replay, and make handlers idempotent. Outbound webhooks are SSRF. | How is a forged or replayed webhook rejected? |
| `Denial_of_Service` | Rate limits, quotas, timeouts, pagination caps, payload size limits. Watch expensive operations (regex, hashing, exports). | What is the most expensive request an anonymous user can make? |
| `CORS_Security` | Never reflect arbitrary `Origin` with credentials. Use an explicit allowlist, no `null` origin. | Which origins may make credentialed requests? |
| `HTTP_Request_Smuggling_Prevention`, `Web_Cache_Security` | Normalise `Content-Length`/`Transfer-Encoding` across proxies. Key caches on everything that varies the response. Never cache authenticated responses publicly (cache deception). | Could a CDN cache a user-specific page? |

## Browser & frontend hardening

| Sheets | Hints | Ask |
|---|---|---|
| `HTTP_Headers`, `Content_Security_Policy`, `HTTP_Strict_Transport_Security`, `Clickjacking_Defense` | CSP with nonces or hashes, HSTS (with preload when ready), `frame-ancestors`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`. | Is there a CSP without `unsafe-inline`? |
| `HTML5_Security`, `Web_Frontend_Security`, `XS_Leaks` | `postMessage` origin checks, no secrets in localStorage, sandboxed iframes, COOP/CORP/Fetch Metadata against cross-site leaks. | Does `postMessage` validate the sender origin? |
| `Third_Party_Javascript_Management`, `Micro_Frontend_Security`, `Browser_Extension_Vulnerabilities` | Subresource Integrity, isolate third-party code, minimise third-party scripts on sensitive pages. | Which third-party scripts run on login or payment pages? |
| `JavaScript_and_TypeScript_Security`, `React_Security`, `Nextjs_Security` | Avoid `dangerouslySetInnerHTML`, `javascript:` URLs, and `eval`. Next.js: protect server actions and API routes, and keep secrets out of client bundles (`NEXT_PUBLIC_`). | Are server-only secrets reachable by the client bundle? |
| `Mobile_Application_Security`, `Pinning` | Platform secure storage, no secrets in the app binary, certificate pinning trade-offs (rotation risk). | What happens when the pinned certificate rotates? |

## Data protection, crypto & secrets

| Sheets | Hints | Ask |
|---|---|---|
| `Cryptographic_Storage`, `Key_Management`, `Post_Quantum_Cryptography` | Use vetted libraries and authenticated encryption (AES-GCM, ChaCha20-Poly1305). Keep keys separate from data, rotate them, use a KMS/HSM. Plan crypto agility. | Where do the keys live, and how are they rotated? |
| `Secrets_Management` | Central secret store, no secrets in code, env dumps, or logs. Short-lived dynamic credentials. Detection and rotation playbook. | How is a leaked secret rotated? |
| `Transport_Layer_Security`, `Transport_Layer_Protection`, `TLS_Cipher_String` | TLS 1.2+ (prefer 1.3), modern cipher suites, HSTS, TLS for internal hops too. | Is any internal hop plaintext? |
| `User_Privacy_Protection`, `Database_Security` | Data minimisation, encryption at rest, least-privileged DB accounts, restrict connectivity to necessary trusted hosts (or use local sockets where suitable), retention policies. | Which personal data is stored, and is all of it needed? |
| `Logging`, `Logging_Vocabulary` | Log auth events, access-control failures, and input validation failures in a standard vocabulary. Never log secrets, tokens, or PII. Neutralise log injection (CR/LF). | Would you detect a credential-stuffing attack from the logs? |
| `Third_Party_Payment_Gateway_Integration`, `AML_Sanctions_AI_Agent_Payments` | Never trust client-side payment status. Verify via server-to-server callback with signature. Bind amount, currency, and order. | Can the client mark an order as paid? |

## AI, LLM & agents

| Sheets | Hints | Ask |
|---|---|---|
| `LLM_Prompt_Injection_Prevention`, `RAG_Security` | Treat all model input (including retrieved docs) as untrusted. Separate instructions from data. Validate and encode model output before it reaches sinks. Enforce authorisation on retrieval per user. | Can a document in the index instruct the model to leak data? |
| `AI_Agent_Security`, `MCP_Security`, `Verifying_Third_Party_Agent_Execution_Evidence` | Least-privilege tools, human approval for destructive actions, sandboxing, tool-description poisoning, audited tool calls. | What is the worst action the agent can take unattended? |
| `Secure_AI_Model_Ops`, `Secure_Coding_with_AI`, `AI-Powered_Advertising_Systems_Security` | Model supply chain (signed artefacts, no pickle models), review AI-generated code, guard against data poisoning. | Where do the model weights come from? |

## Infrastructure, supply chain & platform

| Sheets | Hints | Ask |
|---|---|---|
| `Docker_Security`, `NodeJS_Docker`, `Kubernetes_Security` | Non-root, read-only rootfs, drop capabilities, minimal images, no Docker socket mounts. K8s: RBAC, NetworkPolicies, Pod Security, secrets encryption. | Does any container run as root or privileged? |
| `CI_CD_Security`, `GitHub_Actions_Security` | Pin actions by SHA, least-privilege `GITHUB_TOKEN`, avoid `pull_request_target` with untrusted checkout, no script injection from `${{ github.event.* }}`, OIDC instead of static cloud keys. | Can a fork PR run code with secrets? |
| `Software_Supply_Chain_Security`, `Vulnerable_Dependency_Management`, `Dependency_Graph_SBOM`, `NPM_Security` | Lockfiles, provenance/signing, SBOMs, automated vulnerability scanning, typosquat and install-script awareness. | How fast is a vulnerable dependency detected and patched? |
| `Infrastructure_as_Code_Security`, `Secure_Cloud_Architecture`, `Serverless_FaaS_Security`, `Network_Segmentation`, `Zero_Trust_Architecture`, `Subdomain_Takeover_Prevention` | Scan IaC, least-privilege IAM per function, segment networks, authenticate every hop, remove dangling DNS records. | What can a compromised service reach? |
| `Microservices_Security`, `Microservices_based_Security_Arch_Doc` | Service-to-service auth (mTLS/tokens), edge plus service-level authorisation, document the security architecture. | Does an internal service trust any caller on the network? |
| `C-Based_Toolchain_Hardening`, `Automotive_Security`, `Drone_Security` | Domain-specific hardening (compiler flags, embedded/vehicle threat models). | n/a unless in domain |

## Stack-specific

| Stack | Sheets |
|---|---|
| Python | `FastAPI_Security`, `Django_Security`, `Django_REST_Framework` |
| JS/TS | `Nodejs_Security`, `NPM_Security`, `JavaScript_and_TypeScript_Security`, `React_Security`, `Nextjs_Security` |
| JVM / .NET | `Java_Security`, `Injection_Prevention_in_Java`, `JAAS`, `Bean_Validation`, `DotNet_Security` |
| PHP / Ruby | `PHP_Configuration`, `Laravel`, `Symfony`, `Ruby_on_Rails` |
