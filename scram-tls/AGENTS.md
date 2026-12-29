# wang-mongo-scram-tls

Read [.agents/skills/wang-mongo-scram-tls/SKILL.md](.agents/skills/wang-mongo-scram-tls/SKILL.md). Keep explicit CWANG=1 external archive opt-in and verified TLS before any Mongo bytes, shared bounded engine, private transport, no fallback/replay or secret logs. Only disposable test services.

<!-- wang-cwang-policy:v1 -->
## Native dependency policy

- Default validation is explicit `CWANG=0`. Prefer `CWANG=0 wang check .` and only the affected VM/WBC or supported stock native tests. Keep normal Wang packages free of unnecessary system toolchain/library dependencies.
- Never silently set `CWANG=1` or retry using a hosted toolchain after a stock failure. Unset transitional behavior or a link-only artifact is not proof of stock native execution. Report unsupported targets and actual gaps honestly.
- `CWANG=1` is restricted to an explicitly selected, separately documented external C/native-adapter build (such as a reviewed TLS archive or FFI); it is not the normal/default validation gate. Preserve exact dependency pins and do not broaden runtime/platform claims.
- This optional native adapter requires explicit `CWANG=1` and the exact reviewed external archive for its targeted native gate. Keep pure/source checks at `CWANG=0` where supported; do not claim stock native, VM/WBC TLS or unstaged platforms.
<!-- /wang-cwang-policy:v1 -->
