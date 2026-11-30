# Validação desta versão experimental

- Compilação release para Windows: aprovada.
- Testes da aplicação e do núcleo: 107 aprovados (80 + 1 + 2 + 24).
- CLI: ajuda, versão e caminhos de configuração conferidos com os nomes novos.
- Launcher PowerShell: sintaxe validada; ray tracing e geração de quadros explicitamente desligados.
- Não foi concluído um novo teste de gameplay após a renomeação. A meta de 30 FPS constantes permanece em desenvolvimento.

## Pendência herdada da base

`cargo xtask policy` sinaliza `crates/dimasgta6-loader/src/heap_sites/frame_users.rs`: 2022 dígitos hexadecimais consecutivos na lista `TESTED`, compilada apenas nos testes. A lista contém offsets de janelas de instruções e não foi alterada pela renomeação. O verificador não foi enfraquecido nem a lista removida para ocultar o aviso. Essa checagem automática, portanto, não está aprovada.

O código-fonte e o pacote não incluem arquivos do jogo, dumps de shaders, saves ou caches. A exceção de tabelas BCPack já existente na base está documentada em `docs/asset-policy.md`.
