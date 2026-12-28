# Feedback e diálogos

🌐 **Idioma:** [English](../en/feedback.md) · Português

Um app diz ao usuário o que aconteceu, o que está acontecendo e o que precisa da atenção dele, com o canal mais leve que resolve. Interromper é o último recurso.

## Escolhendo um canal

| Canal | Use para | Comportamento |
|---|---|---|
| **Toast** | O resultado de uma ação que o usuário acabou de fazer, com uma ação opcional como Desfazer | Flutua sobre o conteúdo, fecha sozinho após 4 segundos (`motion.delay.toast`; o temporizador para enquanto o ponteiro ou o foco está sobre ele) e pode ser dispensado; um toast de carregamento permanece até ser atualizado |
| **Alerta** | Um estado da página ou da tarefa que dura: offline, um conflito de sincronização, um período de teste que termina | Embutido no topo da página ou do painel, colorido pelo tipo (informação, sucesso, aviso, perigo); permanece até o estado mudar ou o usuário dispensar; avisos e perigos são anunciados |
| **Diálogo** | Uma decisão que o usuário precisa tomar antes de continuar, como uma ação que não pode ser desfeita | Modal; veja [Diálogos](#diálogos) |
| **Página de status** | Uma página ou painel sem nada para mostrar: vazio, sem resultados, falha ao carregar | Ocupa a área, com o que aconteceu e o que fazer a seguir |
| **Notificação do sistema** | Algo que o usuário deve saber enquanto o app não está em primeiro plano: um download concluído, uma mensagem | Pelo sistema; respeita o Não perturbe |
| **Selo** | O número de itens novos que precisam do usuário, como mensagens não lidas | No item de navegação ou no ícone do app |
| **Progresso** | Um trabalho que leva mais de um segundo | Uma barra para uma tarefa de tamanho conhecido, um indicador giratório nos demais casos; no próprio lugar, ou em um toast para trabalho em segundo plano |

- Use um canal por evento: um toast e uma notificação para a mesma coisa são ruído.
- Um toast para trabalho em segundo plano aparece só enquanto a janela tem o foco; caso contrário, use uma notificação do sistema.
- Um alerta de perigo é para erros que bloqueiam o usuário. Uma ação que falhou e que o usuário pode repetir é um toast com a ação "Tentar de novo".

## Diálogos

- O **título** diz a decisão em uma frase curta, sem ponto final, a menos que seja uma pergunta: "Excluir 3 arquivos permanentemente?". A **mensagem** abaixo diz a consequência, em frases completas: "Você não poderá desfazer isso."
- Os **botões** nomeiam a ação com um verbo, nunca "OK" ou "Sim": "Excluir", "Descartar", "Salvar". Cancelar é "Cancelar".
- **Ordem:** o botão que segue em frente fica por último, no lado final; Cancelar (ou a escolha segura, como "Continuar editando") fica logo antes dele; as outras escolhas vêm antes de Cancelar; um botão que não fecha o diálogo, como Ajuda, fica no lado inicial.
- Um diálogo tem no máximo **um** botão em destaque: a ação que segue em frente, preenchido; quando essa ação destrói algo, é preenchido na cor de perigo.
- **Foco:** um diálogo abre com o foco no botão em destaque, a menos que um dos seus botões destrua algo (exclua, descarte alterações): então o foco fica em Cancelar ou na escolha segura, para que Enter nunca destrua nada por acidente. Esc é Cancelar.
- Prefira [desfazer](user-workflow.md#desfazer-em-vez-de-perguntar) a um diálogo de confirmação sempre que a ação puder ser revertida.
- Um diálogo para uma tarefa que leva mais de alguns segundos, ou que tem mais que um punhado de campos, DEVERIA ser uma página ou um [sheet](layout.md#diálogos-e-sheets).

## Notificações

- Uma notificação tem um título que diz o que aconteceu, em uma frase curta sem ponto final ("Download concluído"), e um corpo com o detalhe ("fotos.zip, 1,2 GB").
- Seu ícone é o do app, ou uma imagem que identifica a origem, como o avatar de um contato.
- Use o som padrão do sistema, ou nenhum; nunca repita ou intensifique uma notificação para chamar a atenção.
- O Não perturbe do sistema e as configurações por app decidem se as notificações aparecem. Um app não adiciona um interruptor global próprio; PODE apontar para as configurações de notificação do sistema.

## Selos

Um **selo de contagem** mostra um número; um **selo de estado** (o Selo de estado do [catálogo](components.md#feedback)) é um rótulo tingido para o estado de um item, como "Beta" ou "Falhou", e segue as [cores de status](color.md#cores-de-status).

- Um selo de contagem conta itens **novos que precisam do usuário** desde a última vez que ele olhou: mensagens não lidas, convites pendentes.
- Nunca mostra totais nem contagens que raramente mudam, como o número de arquivos em uma pasta.
- Desaparece quando o usuário viu os itens, não só quando age sobre eles.
- Acima de 99, mostra "99+".
- Um contador ao lado de um item da barra lateral não é um selo de contagem: ele PODE mostrar um total, como o número de itens de uma pasta, e não tem limite.
