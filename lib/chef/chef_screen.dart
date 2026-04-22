import 'package:flutter/material.dart';
import '../auth/auth_service.dart';
import '../auth/login_screen.dart';
import '../services/api_service.dart';

class ChefScreen extends StatefulWidget {
  final AuthService authService;
  const ChefScreen({super.key, required this.authService});

  @override
  State<ChefScreen> createState() => _ChefScreenState();
}

class _ChefScreenState extends State<ChefScreen> {
  List<dynamic> _pedidos = [];
  bool _loading = true;
  String _filtro = 'PENDIENTE';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.get('/api/chef/pedidos');
      setState(() => _pedidos = data);
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _cambiarEstado(int id, String nuevoEstado) async {
    try {
      await ApiService.put('/api/chef/pedidos/$id/estado', {'estado': nuevoEstado});
      _cargar();
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al actualizar'), backgroundColor: Colors.red));
    }
  }

  List<dynamic> get _pedidosFiltrados =>
      _pedidos.where((p) => p['estado'] == _filtro).toList();

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'PENDIENTE': return Colors.orange;
      case 'EN_PROCESO': return Colors.blue;
      case 'LISTO': return Colors.green;
      default: return Colors.grey;
    }
  }

  String _siguienteEstado(String estado) {
    switch (estado) {
      case 'PENDIENTE': return 'EN_PROCESO';
      case 'EN_PROCESO': return 'LISTO';
      default: return estado;
    }
  }

  String _labelBoton(String estado) {
    switch (estado) {
      case 'PENDIENTE': return 'Iniciar';
      case 'EN_PROCESO': return 'Marcar Listo';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: Row(children: [
          const Icon(Icons.soup_kitchen, color: Color(0xFFE94560)),
          const SizedBox(width: 8),
          Text('Chef ${widget.authService.usuario!.nombre}',
              style: const TextStyle(color: Colors.white, fontSize: 16)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white60),
            onPressed: _cargar,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white60),
            onPressed: () {
              widget.authService.logout();
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => const LoginScreen()));
            },
          ),
        ],
      ),
      body: Column(children: [
        // Filtros
        Container(
          color: const Color(0xFF16213E),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: ['PENDIENTE', 'EN_PROCESO', 'LISTO'].map((estado) {
            final selected = _filtro == estado;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _filtro = estado),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? _colorEstado(estado).withOpacity(0.3)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: selected ? _colorEstado(estado) : Colors.white24),
                  ),
                  child: Text(
                    estado == 'EN_PROCESO' ? 'EN PROCESO' : estado,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: selected ? _colorEstado(estado) : Colors.white54,
                        fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            );
          }).toList()),
        ),
        // Lista
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)))
              : RefreshIndicator(
                  onRefresh: _cargar,
                  child: _pedidosFiltrados.isEmpty
                      ? Center(
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.check_circle_outline,
                                size: 64, color: Colors.white24),
                            const SizedBox(height: 12),
                            Text('No hay pedidos $_filtro',
                                style: const TextStyle(color: Colors.white38)),
                          ]),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _pedidosFiltrados.length,
                          itemBuilder: (_, i) {
                            final p = _pedidosFiltrados[i];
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
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('Pedido #${p['id']}',
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16)),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: _colorEstado(p['estado'])
                                                    .withOpacity(0.2),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(p['estado'],
                                                  style: TextStyle(
                                                      color: _colorEstado(p['estado']),
                                                      fontSize: 12)),
                                            ),
                                          ]),
                                      const SizedBox(height: 4),
                                      Text(p['clienteNombre'] ?? '',
                                          style: const TextStyle(color: Colors.white54)),
                                      const Divider(color: Colors.white12, height: 20),
                                      ...(p['items'] as List).map((item) => Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 4),
                                            child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(item['productoNombre'] ?? '',
                                                      style: const TextStyle(
                                                          color: Colors.white70)),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                        horizontal: 10, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFFE94560)
                                                          .withOpacity(0.2),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text('x${item['cantidad']}',
                                                        style: const TextStyle(
                                                            color: Color(0xFFE94560))),
                                                  ),
                                                ]),
                                          )),
                                      if (p['estado'] != 'LISTO') ...[
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            onPressed: () => _cambiarEstado(
                                                p['id'], _siguienteEstado(p['estado'])),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: _colorEstado(
                                                  _siguienteEstado(p['estado'])),
                                              shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(8)),
                                            ),
                                            child: Text(_labelBoton(p['estado']),
                                                style: const TextStyle(color: Colors.white)),
                                          ),
                                        ),
                                      ],
                                    ]),
                              ),
                            );
                          },
                        ),
                ),
        ),
      ]),
    );
  }
}
