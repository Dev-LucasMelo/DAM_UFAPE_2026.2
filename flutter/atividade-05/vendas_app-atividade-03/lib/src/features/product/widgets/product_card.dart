import 'package:flutter/material.dart';
import 'package:vendas_app/src/application/helpers/currency_helper.dart';
import 'package:vendas_app/src/models/product_model.dart';

/// Card de um produto exibido na grade do catálogo.
///
/// Mostra a imagem, o nome, o preço e os botões de favorito e carrinho.
/// É um widget "burro": não conhece Provider nem ViewModel. Só desenha e
/// avisa a tela (pelos callbacks) quando o usuário toca em um botão.
class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      // A grade já cria o espaçamento entre os cards (spacing do delegate),
      // então zeramos a margem padrão do Card para não somar os dois.
      margin: EdgeInsets.zero,
      // Corta a imagem nos cantos arredondados do Card.
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A imagem ocupa todo o espaço que sobrar depois do texto
          // e dos botões.
          Expanded(child: _buildImage()),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyHelper.format(product.price),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Tooltip(
                  message: product.isFavorite
                      ? 'Remover dos favoritos'
                      : 'Adicionar aos favoritos',
                  child: IconButton(
                    onPressed: onToggleFavorite,
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
                    icon: Icon(
                      product.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: product.isFavorite ? Colors.red : null,
                    ),
                  ),
                ),
                Tooltip(
                  message: 'Adicionar ao carrinho',
                  child: IconButton(
                    onPressed: onAddToCart,
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
                    icon: Icon(
                      Icons.add_shopping_cart,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    if (product.imageUrl.isEmpty) {
      return const _ImagePlaceholder();
    }

    return Image.network(
      product.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const _ImagePlaceholder(),
      // Chamado enquanto a imagem carrega. Quando termina,
      // loadingProgress vem null e devolvemos a própria imagem (child).
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        final total = loadingProgress.expectedTotalBytes;
        return Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            // null = indicador girando sem valor definido.
            value: total != null
                ? loadingProgress.cumulativeBytesLoaded / total
                : null,
          ),
        );
      },
    );
  }
}

/// Alternativa visual exibida quando o produto não tem imagem ou ela
/// não pôde ser carregada. Preenche toda a área da imagem.
class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      // FittedBox reduz o conteúdo se a área da imagem ficar pequena,
      // evitando overflow em cards menores.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.image_not_supported_outlined, size: 40, color: color),
              const SizedBox(height: 4),
              Text(
                'Imagem indisponível',
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}