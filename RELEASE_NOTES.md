# 1.1.2

- A lista sugere quanto comprar para atingir o objetivo em casa, descontando o stock disponível.
- As compras, consumos, edições e remoções de produtos passam a ter a opção «Desfazer».
- Ação rápida «Consumir 1» no inventário e na pesquisa; quantidades inferiores a 1 são consumidas até zero.
- Alterações de stock aplicadas em transações; desfazer preserva movimentos posteriores e evita substituir edições mais recentes.
- Formulário distingue o mínimo do objetivo em casa e valida a relação entre ambos.

# 1.1.1

- Animações ao abrir e fechar a lista de compras e os corredores das lojas, com transições suaves entre separadores e respeito pela opção de reduzir animações.

- As confirmações aparecem na base do ecrã, com o botão de voz a ajustar a posição automaticamente.
- Os produtos passam a carregar o nome e o ícone das categorias personalizadas da base de dados, mantendo o identificador para guardar e filtrar os dados.
- Categorias indisponíveis apresentam uma descrição legível em vez do identificador interno.
- Testes de regressão para categorias personalizadas e para a posição das mensagens.
# 1.1.0

- Interface renovada com um tema comum, navegação adaptada a telemóveis e ecrãs largos e pesquisa direta no inventário.
- Lista de compras visível ao abrir, com deslocação dentro do espaço disponível e ações de compra mais legíveis.
- Correção do corte da lista expandida e das quantidades com vírgula decimal.
- Formulários de produtos unificados, validação de quantidades e possibilidade de repetir uma compra após falha de ligação.
- Corredores com altura ajustável para mostrar todas as categorias, autenticação revista e mensagens em português.

O workflow lê a versão do pubspec.yaml e publica a respetiva tag e o APK quando as alterações são enviadas para o GitHub.
