import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/cart.dart';
import '../../domain/entities/cart_mutation_result.dart';
import '../../domain/entities/cart_warning.dart';
import 'cart_providers.dart';
import 'cart_state.dart';

final cartControllerProvider = NotifierProvider<CartController, CartState>(
  CartController.new,
);

class CartController extends Notifier<CartState> {
  bool _requestRunning = false;
  bool _refreshQueued = false;

  @override
  CartState build() {
    // Start restoration after the initial state is available.
    Future.microtask(refreshCart);

    return const CartState(isLoading: true);
  }

  Future<bool> addItem({required String variantId, int quantity = 1}) {
    return _run(
      mutation: true,
      action: () async {
        var cart = state.cart;

        if (cart == null) {
          final created = await ref.read(createCartProvider)();
          cart = created.cart;

          state = CartState(
            cart: cart,
            isLoading: true,
            warnings: created.warnings,
          );

          await ref.read(cartLocalDataSourceProvider).saveCartId(cart.id);
        }

        final result = await ref.read(addCartItemProvider)(
          cartId: cart.id,
          variantId: variantId,
          quantity: quantity,
        );

        return CartMutationResult(
          cart: result.cart,
          warnings: [...state.warnings, ...result.warnings],
        );
      },
    );
  }

  Future<bool> updateItemQuantity({
    required String lineId,
    required int quantity,
  }) {
    return _run(
      mutation: true,
      action: () {
        return ref.read(updateCartItemQuantityProvider)(
          cartId: _requireCart().id,
          lineId: lineId,
          quantity: quantity,
        );
      },
    );
  }

  Future<bool> removeItem(String lineId) {
    return _run(
      mutation: true,
      action: () {
        return ref.read(removeCartItemProvider)(
          cartId: _requireCart().id,
          lineId: lineId,
        );
      },
    );
  }

  Future<bool> refreshCart() async {
    if (_requestRunning) {
      _refreshQueued = true;
      return false;
    }

    var cartUnavailable = false;

    final success = await _run(
      mutation: false,
      action: () async {
        final storage = ref.read(cartLocalDataSourceProvider);

        final cartId = state.cart?.id ?? await storage.readCartId();

        if (cartId == null) {
          return null;
        }

        final cart = await ref.read(getCartProvider)(cartId);

        if (cart == null) {
          cartUnavailable = true;
          return null;
        }

        return CartMutationResult(cart: cart);
      },
    );

    if (success && cartUnavailable) {
      state = const CartState(
        noticeMessage:
            'Your previous cart is no longer available. '
            'Add a product to start a new cart.',
      );
    }

    return success;
  }

  void dismissWarnings() {
    state = CartState(
      cart: state.cart,
      isLoading: state.isLoading,
      errorMessage: state.errorMessage,
      requiresRefresh: state.requiresRefresh,
    );
  }

  Cart _requireCart() {
    final cart = state.cart;

    if (cart == null) {
      throw StateError('No active cart.');
    }

    return cart;
  }

  Future<bool> _run({
    required bool mutation,
    required Future<CartMutationResult?> Function() action,
  }) async {
    if (_requestRunning) return false;
    if (mutation && state.isLoading) return false;

    if (mutation && state.requiresRefresh) {
      state = CartState(
        cart: state.cart,
        warnings: state.warnings,
        requiresRefresh: true,
        errorMessage: 'Refresh the cart before making another change.',
      );

      return false;
    }

    _requestRunning = true;

    state = CartState(
      cart: state.cart,
      isLoading: true,
      requiresRefresh: state.requiresRefresh,
      warnings: mutation ? const [] : state.warnings,
    );

    try {
      final result = await action();
      final storage = ref.read(cartLocalDataSourceProvider);
      final cart = result?.cart;

      final warnings = mutation
          ? result!.warnings
          : cart == null
          ? const <CartWarning>[]
          : state.warnings;

      if (cart == null) {
        // Only reached after a successful lookup or no saved ID.
        // Keep the previous state until deletion succeeds.
        await storage.clearCartId();
      } else {
        // Retain a successfully mutated cart even if saving fails.
        state = CartState(cart: cart, isLoading: true, warnings: warnings);

        await storage.saveCartId(cart.id);
      }

      state = CartState(cart: cart, warnings: warnings);

      return true;
    } catch (error) {
      state = CartState(
        cart: state.cart,
        warnings: state.warnings,
        requiresRefresh: true,
        errorMessage:
            'Unable to synchronize the cart. Refresh before continuing.',
      );

      return false;
    } finally {
      _requestRunning = false;

      if (_refreshQueued) {
        _refreshQueued = false;
        Future.microtask(refreshCart);
      }
    }
  }

  Future<bool> prepareCheckout(String? customerAccessToken) {
    return _run(
      mutation: true,
      action: () {
        return ref.read(updateCartBuyerIdentityProvider)(
          cartId: _requireCart().id,
          customerAccessToken: customerAccessToken,
        );
      },
    );
  }

  Future<bool> clearCustomerIdentity() async {
    final refreshed = await refreshCart();
    if (!refreshed) return false;

    if (state.cart == null) return true;

    return prepareCheckout(null);
  }
}
