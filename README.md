# DimasGTA6

Fork experimental para Windows, baseado diretamente no **[VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA)**, de **trustno1-coder e colaboradores**, e nos projetos identificados em [CREDITS.md](CREDITS.md). Não é uma versão oficial da Rockstar Games nem dos mantenedores da base.

Esta versão renomeia a interface, os comandos, as crates, os arquivos de configuração e as variáveis de ambiente para DimasGTA6 / `dimasgta6` / `DIMASGTA6_*`.

## Estado atual

A meta de 30 FPS constantes ainda não foi atingida. O último teste antes da renomeação registrou 16,36 FPS nativos na janela de 180–240 segundos da cena de teste, com RTX 4090 e i9-14900K. Isso não é um benchmark de todos os cenários nem uma garantia de desempenho desta compilação.

O launcher incluído usa ray tracing desligado e geração de quadros desligada. Shaders, efeitos e estabilidade continuam em desenvolvimento. O cache de shaders anterior não é reaproveitado automaticamente; a primeira execução pode levar mais tempo.

## Executar

1. Extraia a distribuição completa em uma pasta própria.
2. Execute `Iniciar-DimasGTA6.cmd` e informe o caminho do executável da sua própria cópia do jogo. Também é possível arrastar o executável do jogo para esse launcher.
3. Dependências gráficas adicionais são obtidas pelo programa por seus mecanismos de configuração; não estão incluídas neste pacote.

O pacote não contém jogo, saves, caches, shaders extraídos ou SDKs de terceiros. Nunca publique a pasta de instalação do jogo nem as pastas usadas nos testes.

Dados, configurações e logs ficam por padrão em `%LOCALAPPDATA%\dimasgta6`. A variável `DIMASGTA6_HOME` pode definir outro local. Os arquivos antigos em `%LOCALAPPDATA%\victory` permanecem intactos. Não há migração automática dos saves.

## Avaliação no PortWatch

O launcher normal usa Series S e não comprova o protocolo 1440p → 4K do Lab.
O perfil separado em [docs/portwatch-testing.md](docs/portwatch-testing.md)
prepara uma medição com Series X, DLSS Quality e geração de quadros desligada,
sem reaproveitar configurações de menu. A resolução real e o gameplay ainda
precisam ser verificados. Isso não garante uma listagem independente do fork.

## Compilar o código

Use o Rust indicado em `rust-toolchain.toml`, no Windows com as ferramentas de compilação C++.

```powershell
cargo build --release --locked -p dimasgta6
.\target\release\dimasgta6.exe --help
cargo test --locked -p dimasgta6-core
cargo xtask policy
```

As crates ficam em `crates/dimasgta6-*` e a aplicação em `apps/dimasgta6`. As variáveis `VICTORY_*` foram renomeadas para `DIMASGTA6_*`; configurações antigas precisam ser adaptadas. Consulte `dimasgta6.example.toml` e a pasta `docs`.

## Licença e distribuição

A licença GPL-3.0-or-later e os créditos da base original foram mantidos. Veja [LICENSE](LICENSE), [CREDITS.md](CREDITS.md) e a exceção descrita em [docs/asset-policy.md](docs/asset-policy.md).

Distribua o código-fonte correspondente junto com esta versão. Os nomes VIctory que aparecem em créditos, referências históricas e URLs identificam os projetos de origem; não são a marca ativa deste port.
