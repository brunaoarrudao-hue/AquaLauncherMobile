# AQUA LAUNCHER: MOBILE

Projeto Android nativo (Kotlin + WebView local) para a versão híbrida do Aqua Launcher.

## O que já está implementado

- Aplicativo Android independente, com identidade visual Aqua (preto/ciano).
- Login e cadastro usando o mesmo projeto Supabase/contas do Aqua Launcher para Windows.
- Persistência local do refresh token para manter a sessão entre aberturas.
- Detecção dos aplicativos que aparecem no launcher do Android e abertura pelo próprio app.
- Sincronização da lista de jogos do Windows e aplicativos Android usando a tabela `aqua_device_games`.
- Lista de amigos, pesquisa de usuários e envio de pedido de amizade usando as RPCs sociais já existentes no projeto Aqua.
- Projeto separado: não substitui nem altera o backend Python do Aqua Launcher para Windows.

## Requisitos

- Para compilar pelo GitHub Actions: uma conta GitHub e este projeto enviado a um repositório. Não precisa instalar Android Studio nem Android SDK no PC.
- Para compilar localmente: JDK 17, Gradle 8.9 e Android SDK 35.
- O aplicativo instalado requer Android 8.0 (API 26) ou superior.

## 1. Preparar o Supabase

1. Abra o projeto Supabase já usado pelo Aqua Launcher.
2. Entre em **SQL Editor**.
3. Abra `supabase/aqua_mobile_sync.sql` e execute o conteúdo inteiro.
4. A migração cria a tabela privada `aqua_device_games` e a função autenticada `aqua_sync_games`.

A chave pública `anon/publishable` já usada pelo Aqua Launcher está no cliente. Nunca coloque uma `service_role` no aplicativo.

## 2. Preparar o Aqua Launcher para Windows

1. Faça uma cópia de segurança do `index.html` atual.
2. Substitua o `index.html` do projeto Windows pelo arquivo `desktop-patch/index.html` deste pacote.
3. Não substitua `main.py`.
4. Gere uma nova versão/instalador do Aqua Launcher para Windows.

A alteração acrescenta o envio dos metadados da biblioteca para a nuvem quando o usuário está conectado. Não envia executáveis, caminhos locais, arquivos de save ou senhas.

## 3. Compilar o APK sem Android Studio (GitHub Actions)

1. Crie um repositório no GitHub, por exemplo `AquaLauncherMobile`.
2. Envie o conteúdo desta pasta para a raiz do repositório. A pasta `.github/workflows` precisa ser enviada também.
3. No GitHub, abra a aba **Actions** e habilite workflows, se solicitado.
4. O workflow compila automaticamente quando houver push para `main` ou `master`. Você também pode abrir **Actions > Build Aqua Launcher Mobile APK > Run workflow** para iniciar manualmente.
5. Quando terminar, abra a execução concluída e baixe o artefato **AquaLauncherMobile-debug-apk** na seção **Artifacts**.
6. Extraia o artefato ZIP baixado. Dentro estará `app-debug.apk`, que pode ser instalado no Android.

O workflow gera um APK **debug** para testes, não um APK de lançamento assinado. Não compartilhe esse APK como versão final pública.

### Compilar localmente (opcional)

Se já tiver JDK 17, Gradle 8.9 e Android SDK 35 instalados, execute na raiz do projeto: `gradle assembleDebug`. O APK será criado em `app/build/outputs/apk/debug/app-debug.apk`.

## 4. Abrir no Android Studio (opcional)

1. Extraia a pasta `AquaLauncherMobile`.
2. No Android Studio, escolha **Open** e selecione essa pasta.
3. Aguarde a sincronização do Gradle.
4. Conecte um Android com depuração USB ou inicie um emulador.
5. Pressione **Run** para instalar a versão de desenvolvimento.

## 5. Teste de sincronização

1. Atualize o Supabase com o SQL acima.
2. Instale a versão Windows atualizada e entre na sua conta Aqua.
3. Abra o Aqua Launcher Mobile e entre com a mesma conta.
4. A biblioteca do PC deve aparecer como `Windows PC` e os aplicativos detectados no celular como `Android`.
5. No Android, toque em **Atualizar** depois de instalar ou desinstalar aplicativos.

## 6. Limites desta versão alpha

- Jogos Windows aparecem no Android como itens informativos; o celular não executa arquivos `.exe`.
- Aplicativos Android são detectados pela categoria de aplicativos com ícone no launcher. Alguns apps de sistema podem não aparecer.
- O tempo de jogo sincronizado é o valor que o PC já registra; o Mobile ainda não mede tempo de uso dos aplicativos Android.
- Capas personalizadas, backup ZIP, Game Hub, overlays, controles avançados e o evento Glitch continuam exclusivos do PC nesta primeira alpha.
- A tela social oferece amigos, busca e pedido de amizade; chat, presença em tempo real, perfil completo, conquistas e eventos ainda precisam de adaptação específica para a interface móvel.
- A sessão é guardada localmente no armazenamento privado do aplicativo. Use bloqueio de tela no dispositivo.

## 7. Estrutura

- `app/src/main/java/.../MainActivity.kt`: WebView segura e ponte nativa Android.
- `app/src/main/assets/index.html`: interface mobile e integração Supabase.
- `supabase/aqua_mobile_sync.sql`: tabela e RPC de sincronização.
- `desktop-patch/index.html`: integração correspondente no launcher Windows.
