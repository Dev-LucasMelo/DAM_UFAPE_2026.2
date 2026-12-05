import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vendas_app/src/features/cart/cart_viewmodel.dart';
import 'package:vendas_app/src/features/product/product_viewmodel.dart';
import 'package:vendas_app/src/features/product/widgets/product_card.dart';
import 'package:vendas_app/src/features/cart/widgets/cart_bottom_banner.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  Future<void> _showSortDialog(
    BuildContext context,
    ProductViewModel viewModel,
  ) async {
    const labels = {
      ProductSortOption.nameAsc: 'Nome (A-Z)',
      ProductSortOption.nameDesc: 'Nome (Z-A)',
      ProductSortOption.priceAsc: 'Preço (Menor para Maior)',
      ProductSortOption.priceDesc: 'Preço (Maior para Menor)',
    };

    final selected = await showDialog<ProductSortOption>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Ordenar por:'),
        children: labels.entries
            .map(
              (entry) => SimpleDialogOption(
                onPressed: () => Navigator.pop(dialogContext, entry.key),
                child: Text(entry.value),
              ),
            )
            .toList(),
      ),
    );

    if (selected != null) {
      viewModel.sortBy(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productViewModel = context.watch<ProductViewModel>();
    final cartViewModel = context.read<CartViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Produtos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () => _showSortDialog(context, productViewModel),
            tooltip: 'Ordenar produtos',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/products/form'),
            tooltip: 'Adicionar Produto',
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              itemCount: productViewModel.categories.length,
              itemBuilder: (context, index) {
                final category = productViewModel.categories[index];
                final isSelected = productViewModel.currentCategory == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      productViewModel.filterByCategory(category);
                    },
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: productViewModel.products.isEmpty
                ? const Center(child: Text('Nenhum produto cadastrado.'))
                : GridView.builder(
                    padding: const EdgeInsets.all(12.0),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      // Largura máxima de cada card: o Flutter calcula
                      // quantas colunas cabem na largura disponível.
                      maxCrossAxisExtent: 220,
                      // largura / altura de cada card.
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: productViewModel.products.length,
                    itemBuilder: (context, index) {
                      final product = productViewModel.products[index];
                      return ProductCard(
                        product: product,
                        onToggleFavorite: () =>
                            productViewModel.toggleFavorite(product.id),
                        onAddToCart: () {
                          cartViewModel.addToCart(product);
                          // Feedback rápido; hideCurrentSnackBar evita que
                          // cliques seguidos formem uma fila de avisos.
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${product.name} adicionado ao carrinho',
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: const CartBottomBanner(),
    );
  }
}