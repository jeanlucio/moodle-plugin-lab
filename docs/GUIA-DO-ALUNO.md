# Guia do aluno — Moodle Plugin Lab

Ambiente pronto para desenvolver plugins Moodle com apoio de IA (GitHub Copilot).
Você não instala nada: o Codespace já sobe com o Moodle 5.2 rodando.

---

## 0. O que você precisa antes

- Uma **conta no GitHub** (a sua — não a do professor).
- **GitHub Copilot** ativo nessa conta. Se você é estudante, o caminho gratuito é o
  **GitHub Education**: depois de verificado, você recebe o plano **Copilot Student**.
  **Atenção — aprovação e ativação são duas etapas separadas.** Ser aprovado no GitHub
  Education **não liga o Copilot sozinho**, e a ativação pode levar alguns dias. Para ativar:
  1. Abra <https://github.com/settings/education/benefits>.
  2. Em "Free GitHub developer resources for students and teachers", clique em **Learn more**.
  3. Siga os passos para **ativar o Copilot Student** e escolha as suas preferências de uso.

  Se, mesmo aprovado, a sua conta aparecer como **Copilot Free**, como período de teste ou
  mostrar só opções **pagas**: **não compre nada**. Tente <https://github.com/github-copilot/free_signup>,
  espere alguns dias e tente de novo. Confira o plano atual em <https://github.com/settings/copilot>.
- Nada para instalar no seu computador. Tudo roda no navegador.

Você **não** faz fork nem cópia deste repositório. Ele é a bancada compartilhada: você abre
um Codespace a partir dele (a máquina nasce **na sua conta**, com o **seu** Copilot) e o
código que você desenvolve vai para **repositórios seus** (seção 6).

## 1. Abrir o ambiente

1. Acesse o repositório do laboratório e clique em **Code → aba Cloud** e, na parte
   **Codespaces**, no botão de criar (**+**, *Create a codespace on main*).
2. Espere o VS Code abrir no navegador (a primeira vez leva ~1 min; depois, segundos).
   Se aparecer a janela *"Você confia nos autores dos arquivos nesta pasta?"*, clique em
   **Confiar na pasta e continuar**. Sem isso, o terminal não funciona.
3. Na **primeira vez** que você rodar `plugin-new`, ele pergunta o **seu nome completo** (Enter
   aceita o nome sugerido) — ele vai nos cabeçalhos de licença (`@copyright`) dos arquivos. Para
   mudar depois: `set-author "Seu Nome"`.
4. A aba do **Moodle** abre sozinha na porta 8000. Se não abrir, clique na aba **Portas**
   e no ícone de globo da porta 8000.

> O Codespace **para sozinho** após 30 min sem uso (não gasta cota parado). Para retomar:
> github.com/codespaces → clique no seu. Não crie um novo toda vez.

> **Atenção:** o GitHub **apaga** um Codespace depois de 30 dias parado, com tudo o que você não
> enviou. Para evitar isso, abra github.com/codespaces, clique no menu **⋯** do seu e **desmarque**
> *Auto-delete codespace*. A proteção de verdade é fazer `git push` sempre que terminar.
> Quando não precisar mais do Codespace, apague-o, porque ele ocupa a sua cota de armazenamento.

**Login do site:** usuário `admin`, senha `Sandbox123!`

> No primeiro login, o Moodle pode abrir uma **página de registro do site**. Não preencha nada:
> volte para a página inicial.

---

## 2. Aquecimento: o bloco "Saudação"

Antes do seu plugin de verdade, faça o **exercício 1** para sentir o fluxo inteiro
(criar → commitar → verificar → rodar no Moodle → publicar → CI). Leva ~15 min e o SCOPE já
vem pronto:

**→ [docs/exemplo/PASSOS.md](exemplo/PASSOS.md)**

---

## 3. Trabalho principal: o SCOPE do seu plugin

Antes de escrever qualquer código, todo plugin começa pelo **planejamento**. Crie o
esqueleto do seu plugin:

```
plugin-new local meuplugino
```

(`local` é o tipo; `meuplugino` é o nome curto, minúsculo, só letras.)

Isso cria a pasta `moodle/public/local/meuplugino/` já com um repositório git próprio e o
arquivo **`SCOPE.md`** copiado de `docs/TEMPLATE_SCOPE.md`. **Preenchê-lo é o trabalho
principal.** Use o Copilot Chat para ajudar a pensar cada seção — ele já conhece as regras
do laboratório.

> O `SCOPE.md` é **versionado junto com o plugin** — o professor corrige pelo seu
> repositório, e a revisão por IA compara o que você implementou com o que planejou.
> Commite ele normalmente.
>
> **Só se você for publicar o plugin no Moodle Plugins Directory:** aí sim ele é
> planejamento interno e não deve ir no pacote — adicione `/SCOPE.md export-ignore` ao
> `.gitattributes` do plugin nesse momento.

---

## 4. Desenvolver

- Trabalhe **na janela padrão do Codespace** (raiz `moodle-plugin-lab`) — não abra a pasta
  do plugin como janela separada. Só na raiz o Copilot enxerga toda a documentação e as
  regras do laboratório.
- Escreva o código dentro da pasta do seu plugin (`moodle/public/<tipo>/<nome>/`).
- O **Copilot Chat** segue automaticamente as regras que o `plugin-new` copiou pra dentro do
  seu plugin (`.github/copilot-instructions.md` + `.github/instructions/`). No plano
  **Copilot Student** (e no Free) o modelo é escolhido **automaticamente** (modo *Auto*) — não
  existe seletor de modelo, e tudo bem. Em um plano pago, o seletor aparece.
- Sempre que o Moodle "não ver" uma mudança (novo arquivo de função, `db/`, `version.php`):

  ```
  plugin-upgrade
  ```

- Se o professor atualizar as regras do laboratório, sincronize no seu plugin:

  ```
  cd /workspaces/moodle-plugin-lab && git pull
  cd moodle/public/<tipo>/<seu-plugin>
  plugin-rules
  ```

- Compilar JavaScript AMD (depois de editar `amd/src/*.js`), de dentro da pasta do plugin:

  ```
  npx grunt amd
  plugin-upgrade
  ```

---

## 5. Verificar antes de entregar

| O quê | Comando |
|---|---|
| Estilo (PHPCS) | roda **sozinho** no `git commit` (hook de pre-commit) |
| PHPDoc (o mesmo do CI) | `moodle-check local/meuplugino/version.php` |
| Tipos / API inexistente | `moodle-phpstan local/meuplugino` |
| Testes | `moodle-phpunit local/meuplugino` |
| Cobertura de testes | `moodle-coverage local/meuplugino` |
| Arquivos previstos no SCOPE §6 | `moodle-scope-audit local/meuplugino` |

Se o `git commit` for bloqueado pelo hook, **corrija o que ele apontou** — não tente
burlar. `phpcbf local/meuplugino/arquivo.php` conserta boa parte do estilo sozinho.

---

## 6. Versionar o seu plugin

A pasta do plugin é um repositório git **separado** do laboratório. Commite normalmente
lá dentro:

```
cd moodle/public/local/meuplugino
git add -A && git commit -m "..."
```

Para publicar no seu GitHub (cria o repositório **público** `moodle-<frankenstyle>`):

```
plugin-publish
```

> O repo é **público** — é trabalho para ser avaliado, e a atividade de avaliação
> (`mod_codereview`) só lê repositórios públicos. Para privado: `plugin-publish --private`.

> Na **primeira vez neste Codespace**, `plugin-publish` pede `gh auth login` (GitHub.com →
> HTTPS → Login with a web browser). Feito isso **uma vez**, vale para todos os seus plugins
> e para `git push`/`git pull` — a credencial fica salva e sobrevive a parar/ligar o
> Codespace (só some se você **reconstruir** ou **deletar** ele).

> O código do Moodle e os dados do site (`moodle/`, `moodledata/`) **não** são versionados
> aqui — só o seu plugin. Se você **deletar** o Codespace, só volta o que você tiver
> publicado no seu repositório.

---

## 7. Trabalho em grupo

Cada aluno tem **o seu próprio Codespace** (não dá pra compartilhar um). O que o grupo
compartilha é **o repositório do plugin**.

1. **Um membro** cria o repo e adiciona os colegas como colaboradores:

   ```
   cd moodle/public/<tipo>/<plugin>
   git add -A && git commit -m "..."
   plugin-publish --team login-do-colega1,login-do-colega2
   ```

2. **Cada colega**, no Codespace dele, puxa o plugin pro lugar certo:

   ```
   plugin-clone <dono>/moodle-<plugin> <tipo>/<plugin>
   ```
   (aceita o convite de colaborador que chega por e-mail/notificação primeiro)

3. Daí em diante, todo mundo trabalha com `git pull` / `git commit` / `git push` no mesmo
   repo. Combinem de puxar (`git pull`) antes de começar e empurrar (`git push`) ao terminar,
   pra evitar conflito.

**Cabeçalho `@copyright`:** o grupo combina **uma** string e cada um roda
`set-author "Grupo 3 — Turma X"` (ou o nome da instituição). A autoria individual de cada
trecho fica no **histórico do git** (cada commit tem o autor). Não coloque vários nomes no
`@copyright`.

---

## 8. Plugins de referência

O laboratório já vem com plugins instalados pra você construir **integrações**:

- **`block_playerhud`**, **`filter_playerhud`**, **`availability_playerhud`** — o ecossistema
  PlayerHUD (gamificação).
- **`local_aihub`** — camada BYOK de IA (funciona sem chave, degradando).

O código deles está em `moodle/public/blocks/playerhud/`, etc. — leia como referência de
API, dependência soft (`class_exists()`), Web Services e Privacy Provider.

---

## 9. Problemas comuns

| Sintoma | O que fazer |
|---|---|
| **HTTP 401** ao abrir o Moodle | Abra pela aba **Portas → porta 8000 → globo**, não por URL salva. Se persistir, a porta já está configurada como pública — recarregue. |
| **"Could not register service worker" / erro de webview** | Afeta só webviews (preview de Markdown etc.) — terminal, edição, Copilot Chat e o Moodle funcionam. **Se o navegador mostrar um aviso pedindo permissão, clique em permitir.** Se não pedir e o erro persistir: é bloqueio de cookies de terceiros ou extensão de privacidade — libere `[*.]github.dev`, `[*.]vscode-cdn.net` e `[*.]visualstudio.com`, teste em janela anônima, ou use **`Ctrl+Shift+P` → "Open in VS Code Desktop"** (não tem esse problema). O Edge costuma pedir a permissão e resolver na hora; alguns Chrome com extensões, não. |
| Site fora do ar depois de reabrir o Codespace | `bash .devcontainer/start.sh` |
| Moodle não vê um plugin/mudança nova | `plugin-upgrade` |
| Commit bloqueado pelo hook | Corrija o que o PHPCS apontou (`phpcbf <arquivo>` conserta boa parte). Não burle. |
| Copilot não segue as regras | Cole no chat a regra que ele ignorou (do `.github/copilot-instructions.md`) e peça para refazer o arquivo. Prompts curtos e **um arquivo por vez** funcionam melhor, principalmente no modo *Auto*. |
| **O Codespace não mostra o plano de estudante** (aparece Copilot Free, ou pede para entrar/assinar) | 1) Veja o plano em <https://github.com/settings/copilot>. Se **não** for *Copilot Student*, a ativação ainda não aconteceu — siga a seção 0. 2) Se lá já aparece *Student*: no Codespace, `Ctrl+Shift+P` → **Developer: Reload Window** (ou, no menu de contas, saia e entre de novo no GitHub). O Codespace usa **a conta com que foi criado** — confira que é a conta do estudante, não outra. |
| **"You don't have push permissions"** no repo do laboratório | **Esperado.** Você só lê este repo. Seu código vai para repositórios **seus** (seção 6). Nunca precisa commitar no `moodle-plugin-lab`. |
| Erros vermelhos "**Undefined variable '$plugin'**" (ou `$string`, `$CFG`...) no `version.php`, nos arquivos de `lang/` etc. | São **falsos alarmes** do Intelephense: o Moodle define essas variáveis na hora da execução, então a extensão não as enxerga. O código está certo (quem vale é o hook de pre-commit). Para esconder: `git pull` e **Developer: Reload Window** (`Ctrl+Shift+P`). Se continuar (por exemplo, depois de usar "Adicionar Pasta ao Workspace"): `Ctrl+,` → busque `intelephense diagnostics enable` → **desmarque**; ou aba Extensões → Intelephense → **Desabilitar**. |
| O `@copyright` dos arquivos está com **um comando de terminal**, um nome errado ou "Seu Nome" | O nome do autor ficou errado. Corrija com `set-author "Seu Nome Completo"` (vale para os próximos `plugin-new`). Nos arquivos que já existem, troque o texto depois de `@copyright  2026` pelo seu nome — **o mesmo em todos os arquivos**. Peça ao Copilot: *"troque o @copyright de todos os arquivos para 2026 Seu Nome"*. |
| Nome estranho no Codespace ("miniature robot", etc.) | O GitHub gera um nome aleatório por Codespace. Inofensivo. Renomeie em github.com/codespaces → ⋯ → Rename, se quiser. |

## 10. Referência

- `docs/REGRAS-DE-CODIGO.md` — regras de código completas e comentadas.
- `docs/AMBIENTE.md` — como o ambiente funciona por dentro (banco, servidor, caches).
- `docs/TEMPLATE_SCOPE.md` — o modelo de planejamento.
