# Fluxo do usuário

🌐 **Idioma:** [English](../en/user-workflow.md) · Português

Um app OITO2 respeita o tempo e o trabalho do usuário: abre pronto para usar, lembra onde o usuário estava, nunca perde o que ele fez e sai do caminho quando ele vai embora. Estas regras cobrem a vida de um app, da primeira execução até o fechamento.

## Primeira execução

- O app DEVE abrir direto na janela principal. Sem assistente de configuração e sem diálogo antes da janela: tudo o que o app pode decidir, ele decide com um padrão sensato, e tudo o que pode pedir ao sistema (o nome do usuário, o idioma, a localização, o tema) ele toma do sistema.
- Quando o app precisa de algo antes de ser útil, como uma pasta de músicas ou uma conta, a janela principal mostra uma **página de boas-vindas**: uma [página de status](components.md#feedback) com uma linha curta sobre a situação e uma ação para cada caminho possível, cada uma com um nome e uma descrição de uma linha ("Escolher uma pasta" — "Carregue músicas de uma pasta neste computador ou de uma rede").
- Um trabalho longo na primeira execução, como indexar uma biblioteca, roda em segundo plano enquanto a janela já é utilizável; o que depende dele mostra um indicador de progresso e fica desativado até estar pronto.
- Limpar os dados do app traz de volta o estado de primeira execução, página de boas-vindas incluída.

## Abertura

- Sem tela de abertura (splash screen). A janela aparece de imediato, com placeholders ([skeletons](components.md#feedback)) para o conteúdo que ainda está carregando.
- O app DEVE restaurar onde o usuário estava: o tamanho e a posição da janela, a visão e a seleção abertas, a posição de rolagem e o cursor em um documento.
- Sem conteúdo para mostrar, o app exibe uma página de status com o que o usuário pode fazer a seguir ("Nenhum projeto ainda" e um botão "Novo projeto"), nunca uma área vazia.

## Desfazer em vez de perguntar

Perguntar "Tem certeza?" interrompe toda vez e protege mal, porque os usuários aprendem a confirmar sem ler. Desfazer protege melhor e não custa nada quando a ação era intencional.

- Uma ação que pode ser revertida DEVE acontecer de imediato e oferecer **Desfazer**: um [toast](feedback.md#escolhendo-um-canal) que diz o que aconteceu ("3 arquivos movidos para a lixeira") com um botão Desfazer, e o modificador principal com Z (`Mod+Z`) onde o app tem um histórico de desfazer.
- Uma exclusão move os itens para a lixeira ou os oculta até o toast sumir, para que Desfazer possa trazê-los de volta; a ação se completa mesmo que a janela feche nesse meio tempo.
- Peça confirmação só quando a ação não pode ser desfeita, como esvaziar a lixeira ou sobrescrever um arquivo fora do app, e então siga as [regras de diálogos](feedback.md#diálogos).

## Salvando

- Preferências e configurações se aplicam assim que são alteradas. Uma página de configurações não tem botão Salvar nem Aplicar, e seu diálogo ou página não é modal, para que o efeito apareça ao fundo enquanto o usuário altera.
- Um app que edita documentos DEVERIA salvá-los automaticamente, manter o histórico de desfazer entre as execuções quando puder e oferecer o salvamento explícito só onde o usuário escolhe o nome e o local do arquivo.

## Alterações não salvas

Onde o trabalho não pode ser salvo automaticamente, como um formulário enviado a um servidor, sair dele NÃO DEVE descartar as alterações em silêncio.

- Sair de uma página, escolher outro item em uma página [mestre e detalhe](../../spec/layout.md#master-detail) ou fechar a janela com alterações não salvas pergunta antes, com "Descartar", "Continuar editando" e, quando as alterações podem ser salvas, "Salvar", nessa ordem.
- "Continuar editando" recebe o foco inicial, para que Enter nunca descarte as alterações, e dispensar o diálogo mantém a edição.
- Quando salvar falha, o usuário fica na página com as alterações intactas. As regras exatas, também para uma página com vários formulários: [Leaving with unsaved changes](../../spec/forms.md#leaving-with-unsaved-changes).

## Fechamento

- Fechar a janela fecha o app, ou o oculta enquanto ele termina um trabalho que o usuário iniciou (um download, uma cópia, uma exportação); nunca apenas o minimiza. O app encerra assim que esse trabalho termina.
- Abrir o app de novo enquanto esse trabalho roda mostra a janela como estaria, com o progresso do trabalho.
- Fechar preserva tudo o que a próxima execução restaura (veja [Abertura](#abertura)).

## Trabalho em segundo plano

- O trabalho que o usuário iniciou continua rodando quando a janela fecha, como acima; o trabalho que se repete, como buscar e-mails, pertence a um serviço em segundo plano, não a uma janela aberta.
- Quando um trabalho em segundo plano termina, avise o usuário só se ele não perceberia de outro modo, como um download concluído ou uma sincronização que falhou, e só com o [canal certo](feedback.md#escolhendo-um-canal): um toast enquanto a janela tem o foco, uma notificação do sistema quando não tem.
