# Escolha de controles

🌐 **Idioma:** [English](../en/controls.md) · Português

O controle certo torna uma escolha óbvia antes de o usuário tocar nele. Estas regras dizem qual controle usar para cada escolha, como rotulá-lo e quando ocultá-lo ou desativá-lo. Os controles em si estão no [catálogo de componentes](components.md).

## Escolhas

| A escolha | Controle |
|---|---|
| Um recurso, ligado ou desligado, com efeito imediato | **Interruptor** |
| Uma opção com a qual concordar ou que incluir, aplicada com um formulário | **Caixa de seleção** |
| Várias opções independentes de uma lista | **Caixas de seleção** |
| Uma opção entre duas e cinco, todas dignas de serem vistas | **Botões de opção única**, ou um **grupo de segmentos** quando as opções cabem em uma ou duas palavras ou em um ícone cada |
| Uma opção de uma lista longa | **Seleção** (lista suspensa); com busca quando a lista tem mais de uns quinze itens |
| Uma visão ou modo do mesmo conteúdo, como lista ou grade | **Grupo de segmentos** |
| Um número em um intervalo | **Controle deslizante** quando o valor exato importa pouco, uma **entrada numérica** quando importa |
| Um comando | **Botão**; um **botão de menu** quando há vários comandos relacionados |

- Um **botão de menu** é um botão comum, ou um botão de ícone com tooltip, que abre um menu de comandos. Quando um dos comandos é o principal, use um **botão dividido**: a ação principal no botão, as outras no menu. Um **botão de menu suspenso** tem aparência de campo e escolhe um valor, não um comando.
- Um interruptor nunca fica dentro de um item de lista que abre outra coisa, e nunca precisa de um botão Salvar: ele age de imediato.
- Em um grupo de segmentos, use só ícones ou só texto em todas as opções, sem misturar; opções só com ícone têm tooltips.
- Clicar ou tocar no rótulo de uma caixa de seleção, de um botão de opção única ou de um interruptor o alterna.

## Rótulos

- Um **interruptor** nomeia o recurso, não a ação nem o estado: "Notificações", "Atualizações automáticas"; não "Ativar notificações" nem "Ligado".
- O rótulo de uma **caixa de seleção** é uma frase curta que fica verdadeira quando ela está marcada: "Lembrar este dispositivo".
- Um **botão** nomeia a ação com um verbo, ou o lugar para onde vai: "Salvar", "Adicionar conta", "Importar 20 fotos". Nunca um estado ("Bateria fraca") nem "OK".
- Um **botão só com ícone** sempre tem uma tooltip que nomeia sua ação e mostra o atalho, se houver: "Buscar (Ctrl+F)".
- Um **campo de busca** diz o que ele busca: "Buscar contatos"; para um serviço online, o nome do serviço.
- Um **botão de voltar** nomeia o destino quando isso ajuda mais que só uma seta: "Todas as configurações".

## Desativado ou oculto

- **Desative** um controle cuja ação ainda não é possível, mas será: Avançar sem histórico, Excluir sem nada selecionado. O usuário o vê, e as tecnologias assistivas ainda o anunciam.
- **Oculte** um controle que não se aplica aqui de jeito nenhum: configurações de uma segunda tela quando há uma só, um botão de limpar em um campo de busca vazio. Quando ele aparece ou desaparece enquanto o usuário olha, isso acontece com uma transição curta.
- Um controle desativado DEVERIA dizer o motivo em sua tooltip quando ele não é óbvio ("Selecione um arquivo para excluir").
- Nunca mostre um controle que não faz nada quando usado.

## Menus, popovers e diálogos

- Um **menu** lista comandos ou opções, cada um um verbo ou um lugar; ele fecha quando um é escolhido.
- Um **popover** guarda poucos controles rápidos sobre aquilo para que aponta, como o zoom de um documento; fecha quando o usuário clica fora. Não serve para uma lista simples de comandos (use um menu) nem para uma tarefa que leva mais de alguns segundos (use um diálogo, um sheet ou uma página).
- Um item de menu que precisa de mais informações antes de agir termina com reticências: "Renomear…", "Exportar…". Veja [Conteúdo](content.md#caracteres-tipográficos).

## Preferências

- Coloque uma configuração junto do que ela afeta quando o usuário a muda com frequência, como a ordenação acima de uma lista; reúna o resto na página de configurações do app.
- As configurações se aplicam de imediato e não precisam de botão Salvar ([Salvando](user-workflow.md#salvando)).
- Uma página de configurações com vários grupos usa uma página [mestre e detalhe](../../spec/layout.md#master-detail), ou abas quando há de dois a cinco grupos.
