import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/product_model.dart';
import '../model/cart_item_model.dart';

class ProductController extends GetxController {
  final RxList<Product> products = <Product>[].obs;
  final RxList<CartItem> cart = <CartItem>[].obs;
  final RxDouble total = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadProducts();
  }

  void _loadProducts() {
    products.assignAll([
      Product(id: '001', name: 'Acetaminofén 500mg x10',  category: 'Analgésico',      price: 3500,  stock: 50, imageUrl: "https://cpsaracing.com/wp-content/uploads/2023/11/acetaminofen-1200x600.jpg"),
      Product(id: '002', name: 'Ibuprofeno 400mg x10',    category: 'Analgésico',      price: 4200,  stock: 40, imageUrl: "https://droxicolprd.vtexassets.com/arquivos/ids/162102/ibuprofeno-600-mg-caja-x-50-tabletas-mk-5841-6672.jpg?v=638787011304270000"),
      Product(id: '003', name: 'Loratadina 10mg x10',     category: 'Antialérgico',    price: 5800,  stock: 30, imageUrl: "https://du3hj28fogfli.cloudfront.net/Custom/Content/Products/67/49/67493_loratadina-10mg-com-12-comprimidos-cimed-p54580_m1_638055097414477284.png"),
      Product(id: '004', name: 'Omeprazol 20mg x10',      category: 'Gastrointestinal',price: 6500,  stock: 25, imageUrl: "https://efalaboratorios.com.uy/wp-content/uploads/2023/02/omeprazol-efa-10-1-1.png"),
      Product(id: '005', name: 'Amoxicilina 500mg x10',   category: 'Antibiótico',     price: 12000, stock: 20, imageUrl: "https://resources.claroshop.com/imagenes-sanborns-ii/1200/7501349021570.jpg"),
      Product(id: '006', name: 'Metformina 850mg x30',    category: 'Antidiabético',   price: 8900,  stock: 15, imageUrl: "https://farmaciasgi.com.mx/wp-content/uploads/2023/04/509099_Metformina-Tab-C30-850-Mg_Metformina-Tab-600x600.png"),
      Product(id: '007', name: 'Atorvastatina 20mg x30',  category: 'Cardiovascular',  price: 15000, stock: 18, imageUrl: "https://farmaciaschilespa.cl/wp-content/uploads/2022/11/atorvastatina-80.jpg"),
      Product(id: '008', name: 'Suero Oral Sabor Mora',   category: 'Rehidratación',   price: 2800,  stock: 60, imageUrl: "https://arteli.vtexassets.com/arquivos/ids/203916/7501125174797_00.jpg?v=638576448362530000"),
      Product(id: '009', name: 'Vitamina C 1000mg x30',   category: 'Vitaminas',       price: 9500,  stock: 35, imageUrl: "https://el-sembrador.com.ar/wp-content/uploads/2025/04/NATURAL-LIFE-COMPRIMIDOS-VITAMINA-C-1000-MG-X30-U.png"),
      Product(id: '010', name: 'Gel Antibacterial 250ml', category: 'Higiene',         price: 7200,  stock: 45, imageUrl: "https://www.beohemp.com/wp-content/uploads/2021/04/Gel1.jpg"),
    ]);
  }

  void addToCart(Product product) {
    if (product.stock <= 0) {
      Get.snackbar('no_stock_title'.tr, '${product.name} ${'no_stock_body'.tr}',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    product.stock--;
    products.refresh();
    final index = cart.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      cart[index].quantity++;
      cart.refresh();
    } else {
      cart.add(CartItem(product: product));
    }
    _recalculateTotal();
  }

  void removeFromCart(CartItem item) {
    item.product.stock++;
    products.refresh();
    if (item.quantity > 1) {
      item.quantity--;
      cart.refresh();
    } else {
      cart.remove(item);
    }
    _recalculateTotal();
  }

  void clearCart() {
    for (final item in cart) {
      item.product.stock += item.quantity;
    }
    products.refresh();
    cart.clear();
    total.value = 0.0;
  }

  void confirmSale() {
    cart.clear();
    total.value = 0.0;
    Get.snackbar(
      'sale_ok_title'.tr,
      'sale_ok_body'.tr,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade800,
      colorText: Colors.white,
    );
  }

  void _recalculateTotal() {
    total.value = cart.fold(0.0, (sum, item) => sum + item.subtotal);
  }
}
