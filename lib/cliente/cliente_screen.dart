import 'package:flutter/material.dart';
import '../auth/auth_service.dart';
import '../auth/login_screen.dart';
import '../models/producto.dart';
import '../models/item_carrito.dart';
import '../services/api_service.dart';

class ClienteScreen extends StatefulWidget {
  final AuthService authService;
  const ClienteScreen({super.key, required this.authService});

  @override
  State<ClienteScreen> createState() => _ClienteScreenState();
}

class _ClienteScreenState extends State<ClienteScreen> {
  int _tabIndex = 0;
  final List<ItemCarrito> _carrito = [];

  void _agregarAlCarrito(Producto p) {
    setState(() {
      final idx = _carrito.indexWhere((i) => i.producto.id == p.id);
      if (idx >= 0) {
        _carrito[idx].cantidad++;
      } else {
        _carrito.add(ItemCarrito(producto: p));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${p.nombre} agregado'),
      duration: const Duration(seconds: 1),
      backgroundColor: const Color(0xFFE94560),
    ));
  }

  void _logout() {
    widget.authService.logout();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  int get _totalItems => _carrito.fold(0, (s, i) => s + i.cantidad);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: Row(children: [
          const Icon(Icons.person, color: Color(0xFFE94560)),
          const SizedBox(width: 8),
          Text('Hola, ${widget.authService.usuario!.nombre}',
              style: const TextStyle(color: Colors.white, fontSize: 16)),
        ]),
        actions: [
          if (_tabIndex == 0)
            Stack(children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart, color: Colors.white),
                onPressed: () => setState(() => _tabIndex = 1),
              ),
              if (_totalItems > 0)
                Positioned(
                  right: 6, top: 6,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: const Color(0xFFE94560),
                    child: Text('$_totalItems',
                        style: const TextStyle(color: Colors.white, fontSize: 10)),
                  ),
                ),
            ]),
          IconButton(
              icon: const Icon(Icons.logout, color: Colors.white60),
              onPressed: _logout),
        ],
      ),
      body: [
        _MenuTab(onAgregar: _agregarAlCarrito),
        _CarritoTab(
          carrito: _carrito,
          authService: widget.authService,
          onPedidoRealizado: () => setState(() {
            _carrito.clear();
            _tabIndex = 2;
          }),
          onCantidadChanged: () => setState(() {}),
        ),
        _MisPedidosTab(authService: widget.authService),
      ][_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        backgroundColor: const Color(0xFF16213E),
        selectedItemColor: const Color(0xFFE94560),
        unselectedItemColor: Colors.white38,
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu), label: 'Menú'),
          BottomNavigationBarItem(
            icon: Stack(children: [
              const Icon(Icons.shopping_cart),
              if (_totalItems > 0)
                Positioned(
                  right: 0, top: 0,
                  child: CircleAvatar(
                    radius: 7,
                    backgroundColor: const Color(0xFFE94560),
                    child: Text('$_totalItems',
                        style: const TextStyle(color: Colors.white, fontSize: 9)),
                  ),
                ),
            ]),
            label: 'Carrito',
          ),
          const BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long), label: 'Mis Pedidos'),
        ],
      ),
    );
  }
}

// ─── TAB MENÚ ───────────────────────────────────────────────────
class _MenuTab extends StatefulWidget {
  final Function(Producto) onAgregar;
  const _MenuTab({required this.onAgregar});

  @override
  State<_MenuTab> createState() => _MenuTabState();
}

class _MenuTabState extends State<_MenuTab> {
  List<Producto> _productos = [];
  bool _loading = true;
  String _categoriaSeleccionada = 'Todos';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.get('/api/productos');
      setState(() => _productos =
          (data as List).map((p) => Producto.fromJson(p)).toList());
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  List<String> get _categorias {
    final cats = _productos.map((p) => p.categoria).toSet().toList();
    return ['Todos', ...cats];
  }

  List<Producto> get _filtrados => _categoriaSeleccionada == 'Todos'
      ? _productos.where((p) => p.disponible).toList()
      : _productos
          .where((p) => p.categoria == _categoriaSeleccionada && p.disponible)
          .toList();

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)));

    return Column(children: [
      // Categorías
      SizedBox(
        height: 50,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: _categorias.length,
          itemBuilder: (_, i) {
            final cat = _categorias[i];
            final selected = cat == _categoriaSeleccionada;
            return GestureDetector(
              onTap: () => setState(() => _categoriaSeleccionada = cat),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFFE94560) : const Color(0xFF16213E),
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(cat,
                    style: TextStyle(
                        color: selected ? Colors.white : Colors.white54,
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
              ),
            );
          },
        ),
      ),
      // Productos
      Expanded(
        child: RefreshIndicator(
          onRefresh: _cargar,
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _filtrados.length,
            itemBuilder: (_, i) {
              final p = _filtrados[i];
              return Card(
                color: const Color(0xFF16213E),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Center(
                          child: p.imagenUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    ApiService.fixImageUrl(p.imagenUrl),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    errorBuilder: (_, __, ___) => Icon(
                                      _iconCategoria(p.categoria),
                                      size: 56,
                                      color: const Color(0xFFE94560).withAlpha(178),
                                    ),
                                  ),
                                )
                              : Icon(
                                  _iconCategoria(p.categoria),
                                  size: 56,
                                  color: const Color(0xFFE94560).withAlpha(178),
                                ),
                        ),
                      ),
                      Text(p.nombre,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (p.descripcion.isNotEmpty)
                        Text(p.descripcion,
                            style: const TextStyle(color: Colors.white38, fontSize: 11),
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('\$${p.precio.toStringAsFixed(2)}',
                            style: const TextStyle(
                                color: Color(0xFFE94560),
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                        GestureDetector(
                          onTap: () => widget.onAgregar(p),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE94560),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.add, color: Colors.white, size: 18),
                          ),
                        ),
                      ]),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ]);
  }

  IconData _iconCategoria(String cat) {
    switch (cat) {
      case 'Bebidas': return Icons.local_drink;
      case 'Postres': return Icons.cake;
      case 'Entradas': return Icons.set_meal;
      default: return Icons.fastfood;
    }
  }
}

// ─── TAB CARRITO ─────────────────────────────────────────────────
class _CarritoTab extends StatefulWidget {
  final List<ItemCarrito> carrito;
  final AuthService authService;
  final VoidCallback onPedidoRealizado;
  final VoidCallback onCantidadChanged;

  const _CarritoTab({
    required this.carrito,
    required this.authService,
    required this.onPedidoRealizado,
    required this.onCantidadChanged,
  });

  @override
  State<_CarritoTab> createState() => _CarritoTabState();
}

class _CarritoTabState extends State<_CarritoTab> {
  bool _loading = false;

  double get _total =>
      widget.carrito.fold(0, (s, i) => s + i.subtotal);

  Future<void> _realizarPedido() async {
    if (widget.carrito.isEmpty) return;
    setState(() => _loading = true);
    try {
      await ApiService.post('/api/cliente/pedidos', {
        'items': widget.carrito.map((i) => {
              'productoId': i.producto.id,
              'cantidad': i.cantidad,
            }).toList(),
      });
      widget.onPedidoRealizado();
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al realizar pedido'),
              backgroundColor: Colors.red));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.carrito.isEmpty) {
      return const Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.white24),
          SizedBox(height: 16),
          Text('Tu carrito está vacío',
              style: TextStyle(color: Colors.white38, fontSize: 16)),
        ]),
      );
    }

    return Column(children: [
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: widget.carrito.length,
          itemBuilder: (_, i) {
            final item = widget.carrito[i];
            return Card(
              color: const Color(0xFF16213E),
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: item.producto.imagenUrl != null
                        ? Image.network(
                            ApiService.fixImageUrl(item.producto.imagenUrl),
                            width: 56, height: 56, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 56, height: 56,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE94560).withAlpha(40),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.fastfood, color: Color(0xFFE94560)),
                            ),
                          )
                        : Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE94560).withAlpha(40),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.fastfood, color: Color(0xFFE94560)),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item.producto.nombre,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      Text('\$${item.producto.precio.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.white54)),
                    ]),
                  ),
                  Row(children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.white54),
                      onPressed: () {
                        setState(() {
                          if (item.cantidad > 1) {
                            item.cantidad--;
                          } else {
                            widget.carrito.removeAt(i);
                          }
                        });
                        widget.onCantidadChanged();
                      },
                    ),
                    Text('${item.cantidad}',
                        style: const TextStyle(color: Colors.white, fontSize: 16)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Color(0xFFE94560)),
                      onPressed: () {
                        setState(() => item.cantidad++);
                        widget.onCantidadChanged();
                      },
                    ),
                  ]),
                ]),
              ),
            );
          },
        ),
      ),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF16213E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Total', style: TextStyle(color: Colors.white54, fontSize: 16)),
            Text('\$${_total.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _realizarPedido,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE94560),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Realizar Pedido',
                      style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ]),
      ),
    ]);
  }
}

// ─── TAB MIS PEDIDOS ─────────────────────────────────────────────
class _MisPedidosTab extends StatefulWidget {
  final AuthService authService;
  const _MisPedidosTab({required this.authService});

  @override
  State<_MisPedidosTab> createState() => _MisPedidosTabState();
}

class _MisPedidosTabState extends State<_MisPedidosTab> {
  List<dynamic> _pedidos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.get('/api/cliente/pedidos');
      setState(() => _pedidos = data);
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'PENDIENTE': return Colors.orange;
      case 'EN_PROCESO': return Colors.blue;
      case 'LISTO': return Colors.green;
      case 'ENTREGADO': return Colors.grey;
      default: return Colors.white;
    }
  }

  IconData _iconEstado(String estado) {
    switch (estado) {
      case 'PENDIENTE': return Icons.hourglass_empty;
      case 'EN_PROCESO': return Icons.soup_kitchen;
      case 'LISTO': return Icons.check_circle;
      case 'ENTREGADO': return Icons.done_all;
      default: return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)))
        : RefreshIndicator(
            onRefresh: _cargar,
            child: _pedidos.isEmpty
                ? const Center(
                    child: Text('No tienes pedidos aún',
                        style: TextStyle(color: Colors.white38)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pedidos.length,
                    itemBuilder: (_, i) {
                      final p = _pedidos[i];
                      return Card(
                        color: const Color(0xFF16213E),
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                              color: _colorEstado(p['estado']).withOpacity(0.4)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              Text('Pedido #${p['id']}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              Row(children: [
                                Icon(_iconEstado(p['estado']),
                                    color: _colorEstado(p['estado']), size: 18),
                                const SizedBox(width: 4),
                                Text(p['estado'],
                                    style: TextStyle(
                                        color: _colorEstado(p['estado']), fontSize: 13)),
                              ]),
                            ]),
                            const Divider(color: Colors.white12, height: 16),
                            ...(p['items'] as List).map((item) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 3),
                                  child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(item['productoNombre'] ?? '',
                                            style: const TextStyle(color: Colors.white70)),
                                        Text('x${item['cantidad']}',
                                            style: const TextStyle(color: Colors.white38)),
                                      ]),
                                )),
                            const Divider(color: Colors.white12, height: 16),
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              const Text('Total',
                                  style: TextStyle(color: Colors.white54)),
                              Text('\$${(p['total'] as num).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                            ]),
                          ]),
                        ),
                      );
                    },
                  ),
          );
  }
}
