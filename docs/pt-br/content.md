# Conteúdo

🌐 **Idioma:** [English](../en/content.md) · Português

O texto da interface nos apps OITO2 é curto, direto e calmo. Os componentes trazem seus próprios textos, em inglês e em português do Brasil, do [catálogo de textos](../../l10n/) do produto; um app escreve o resto com a mesma voz.

## Voz

- **Curta.** Os rótulos têm de uma a três palavras; as mensagens, uma frase. Corte "por favor", "com sucesso" e "simplesmente".
- **Direta.** Trate o usuário por "você" só quando necessário; diga o que aconteceu e o que fazer em seguida.
- **Calma.** Sem pontos de exclamação, sem culpar ("Entrada inválida" vira "Informe uma data como 31/12/2026"), sem piadas em erros.
- **Concreta.** Nomeie a coisa: "Excluir 3 arquivos?", não "Tem certeza?".

## Estilo

| Elemento | Regra | Exemplo |
|---|---|---|
| Botões e itens de menu | Um verbo, só a primeira letra maiúscula | "Salvar", "Escolher um arquivo", "Mover coluna para a direita" |
| Títulos e rótulos | Só a primeira letra maiúscula: apenas a primeira palavra e os nomes próprios em maiúscula | "Agenda semanal", "Alto contraste" |
| Estados | Um adjetivo ou particípio | "Offline", "Concluído", "Fraca" |
| Dicas e placeholders | Um fragmento, sem ponto final | "Buscar ou executar um comando" |
| Mensagens e erros | Uma frase, com ponto final quando tem mais de uma oração | "Este campo é obrigatório" |
| Confirmações | A ação como botão, a consequência no texto | Texto: "Os 3 arquivos serão excluídos permanentemente." Botão: "Excluir" |
| Reticências | Só em um item que pede mais informações antes de agir | "Renomear…" |

- Use a mesma palavra para a mesma coisa em todo lugar (o catálogo define as palavras dos componentes).
- Escreva números como algarismos, com as unidades e os formatos abaixo.

## Formatos

Números, tamanhos e horários são formatados pelos SDKs com regras especificadas, para que sejam lidos da mesma forma em todas as tecnologias:

| O quê | Regra | Exemplo (pt-BR) |
|---|---|---|
| Tamanhos em bytes | [Byte sizes](../../spec/format.md#byte-sizes) | 1,2 GB |
| Números compactos | [Compact numbers](../../spec/format.md#compact-numbers) | 12,3 mil |
| Horários relativos | [Relative times](../../spec/format.md#relative-times) | há 3 minutos |
| Datas e horas | O formato da localidade, vindo da plataforma | |

## Idiomas

- Os componentes falam **inglês** e **português do Brasil**; a localidade do app escolhe o idioma, com recuo para o mesmo idioma em outra região e depois para o inglês ([Locale fallback](../../spec/l10n.md#locale-fallback)).
- Um rótulo que o app passa a um componente sempre prevalece sobre o texto do catálogo.
- Escreva os textos para que possam crescer: o português costuma ser de 20 a 30 % mais longo que o inglês, então não dimensione os controles pelo texto em português nem pelo em inglês; deixe-os se ajustar ao texto.
- Plurais e escolhas fazem parte da mensagem (ICU), nunca montados juntando pedaços: "1 erro no formulário", "3 erros no formulário".

## Como alterar o catálogo

Os textos dos componentes ficam em [`l10n/`](../../l10n/) e são gerados em todo pacote de tokens. Para adicionar ou alterar um, veja [Como alterar um texto](contribuindo.md#como-alterar-um-texto).
