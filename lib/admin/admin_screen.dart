import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../auth/auth_service.dart';
import '../auth/login_screen.dart';
import '../services/api_service.dart';

class AdminScreen extends StatefulWidget {
  final AuthService authService;
  const AdminScreen({super.key, required this.authService});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tabIndex = 0;

  void _logout() {
    widget.authService.logout();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      _UsuariosTab(),
      _MenuTab(),
      _PedidosTab(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        title: Row(children: [
          const Icon(Icons.admin_panel_settings, color: Color(0xFFE94560)),
          const SizedBox(width: 8),
          Text('Hola, ${widget.authService.usuario!.nombre}',
              style: const TextStyle(color: Colors.white, fontSize: 16)),
        ]),
        actions: [
          IconButton(
              icon: const Icon(Icons.logout, color: Colors.white60),
              onPressed: _logout)
        ],
      ),
      body: tabs[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        backgroundColor: const Color(0xFF16213E),
        selectedItemColor: const Color(0xFFE94560),
        unselectedItemColor: Colors.white38,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Usuarios'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Menú'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Pedidos'),
        ],
      ),
    );
  }
}

// ─── TAB USUARIOS ───────────────────────────────────────────────
class _UsuariosTab extends StatefulWidget {
  @override
  State<_UsuariosTab> createState() => _UsuariosTabState();
}

class _UsuariosTabState extends State<_UsuariosTab> {
  List<dynamic> _usuarios = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.get('/api/admin/usuarios');
      setState(() => _usuarios = data);
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _toggle(int id) async {
    await ApiService.put('/api/admin/usuarios/$id/toggle', {});
    _cargar();
  }

  Color _colorRol(String role) {
    switch (role) {
      case 'ADMIN': return Colors.purple;
      case 'CHEF': return Colors.orange;
      default: return Colors.blue;
    }
  }

  void _abrirCrear() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16213E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _CrearUsuarioForm(onCreado: _cargar),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirCrear,
        backgroundColor: const Color(0xFFE94560),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Nuevo', style: TextStyle(color: Colors.white)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)))
          : RefreshIndicator(
              onRefresh: _cargar,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _usuarios.length,
                itemBuilder: (_, i) {
                  final u = _usuarios[i];
                  return Card(
                    color: const Color(0xFF16213E),
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _colorRol(u['role']),
                        child: Text(u['nombre'][0].toUpperCase(),
                            style: const TextStyle(color: Colors.white)),
                      ),
                      title: Text(u['nombre'],
                          style: const TextStyle(color: Colors.white)),
                      subtitle: Text(u['email'],
                          style: const TextStyle(color: Colors.white54)),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _colorRol(u['role']).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(u['role'],
                              style: TextStyle(color: _colorRol(u['role']), fontSize: 11)),
                        ),
                        Switch(
                          value: u['activo'],
                          activeColor: const Color(0xFFE94560),
                          onChanged: (_) => _toggle(u['id']),
                        ),
                      ]),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

// ─── TAB MENÚ ───────────────────────────────────────────────────
class _MenuTab extends StatefulWidget {
  @override
  State<_MenuTab> createState() => _MenuTabState();
}

class _MenuTabState extends State<_MenuTab> {
  List<dynamic> _productos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.get('/api/productos');
      setState(() => _productos = data);
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  void _abrirFormProducto([Map<String, dynamic>? producto]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16213E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ProductoForm(producto: producto, onGuardado: _cargar),
    );
  }

  Future<void> _eliminar(int id) async {
    await ApiService.delete('/api/admin/productos/$id');
    _cargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormProducto(),
        backgroundColor: const Color(0xFFE94560),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Producto', style: TextStyle(color: Colors.white)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)))
          : RefreshIndicator(
              onRefresh: _cargar,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _productos.length,
                itemBuilder: (_, i) {
                  final p = _productos[i];
                  return Card(
                    color: const Color(0xFF16213E),
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: p['imagenUrl'] != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                ApiService.fixImageUrl(p['imagenUrl']),
                                width: 48, height: 48, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => CircleAvatar(
                                  backgroundColor: const Color(0xFFE94560).withAlpha(40),
                                  child: const Icon(Icons.fastfood, color: Color(0xFFE94560)),
                                ),
                              ),
                            )
                          : CircleAvatar(
                              backgroundColor: const Color(0xFFE94560).withAlpha(40),
                              child: const Icon(Icons.fastfood, color: Color(0xFFE94560)),
                            ),
                      title: Text(p['nombre'],
                          style: const TextStyle(color: Colors.white)),
                      subtitle: Text(
                          '${p['categoria']} • \$${p['precio']}',
                          style: const TextStyle(color: Colors.white54)),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.white54),
                          onPressed: () => _abrirFormProducto(p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _eliminar(p['id']),
                        ),
                      ]),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

// ─── TAB PEDIDOS ────────────────────────────────────────────────
class _PedidosTab extends StatefulWidget {
  @override
  State<_PedidosTab> createState() => _PedidosTabState();
}

class _PedidosTabState extends State<_PedidosTab> {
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
      final data = await ApiService.get('/api/admin/pedidos');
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

  @override
  Widget build(BuildContext context) {
    return _loading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFFE94560)))
        : RefreshIndicator(
            onRefresh: _cargar,
            child: _pedidos.isEmpty
                ? const Center(
                    child: Text('No hay pedidos',
                        style: TextStyle(color: Colors.white54)))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pedidos.length,
                    itemBuilder: (_, i) {
                      final p = _pedidos[i];
                      return Card(
                        color: const Color(0xFF16213E),
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ExpansionTile(
                          iconColor: Colors.white54,
                          collapsedIconColor: Colors.white54,
                          leading: CircleAvatar(
                            backgroundColor:
                                _colorEstado(p['estado']).withOpacity(0.2),
                            child: Text('#${p['id']}',
                                style: TextStyle(
                                    color: _colorEstado(p['estado']),
                                    fontSize: 12)),
                          ),
                          title: Text(p['clienteNombre'] ?? 'Cliente',
                              style: const TextStyle(color: Colors.white)),
                          subtitle: Row(children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _colorEstado(p['estado']).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(p['estado'],
                                  style: TextStyle(
                                      color: _colorEstado(p['estado']),
                                      fontSize: 11)),
                            ),
                            const SizedBox(width: 8),
                            Text('\$${p['total']}',
                                style: const TextStyle(color: Colors.white54)),
                          ]),
                          children: [
                            ...(p['items'] as List).map((item) => ListTile(
                                  dense: true,
                                  title: Text(item['productoNombre'] ?? '',
                                      style: const TextStyle(color: Colors.white70)),
                                  trailing: Text('x${item['cantidad']}',
                                      style: const TextStyle(color: Colors.white54)),
                                )),
                          ],
                        ),
                      );
                    },
                  ),
          );
  }
}

// ─── FORM CREAR USUARIO ─────────────────────────────────────────
class _CrearUsuarioForm extends StatefulWidget {
  final VoidCallback onCreado;
  const _CrearUsuarioForm({required this.onCreado});

  @override
  State<_CrearUsuarioForm> createState() => _CrearUsuarioFormState();
}

class _CrearUsuarioFormState extends State<_CrearUsuarioForm> {
  final _nombreCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _rol = 'CHEF';
  bool _loading = false;

  Future<void> _crear() async {
    if (_nombreCtrl.text.isEmpty || _emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) return;
    setState(() => _loading = true);
    try {
      await ApiService.post('/api/admin/usuarios', {
        'nombre': _nombreCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'password': _passCtrl.text.trim(),
        'role': _rol,
      });
      widget.onCreado();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al crear usuario'), backgroundColor: Colors.red));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Crear Usuario',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        _campo(_nombreCtrl, 'Nombre', Icons.person),
        const SizedBox(height: 12),
        _campo(_emailCtrl, 'Email', Icons.email, type: TextInputType.emailAddress),
        const SizedBox(height: 12),
        _campo(_passCtrl, 'Contraseña', Icons.lock, obscure: true),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _rol,
          dropdownColor: const Color(0xFF1A1A2E),
          decoration: _inputDeco('Rol', Icons.badge),
          items: ['CHEF', 'CLIENTE'].map((r) => DropdownMenuItem(
              value: r, child: Text(r, style: const TextStyle(color: Colors.white)))).toList(),
          onChanged: (v) => setState(() => _rol = v!),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity, height: 50,
          child: ElevatedButton(
            onPressed: _loading ? null : _crear,
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE94560),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: _loading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Crear', style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ),
      ]),
    );
  }

  Widget _campo(TextEditingController ctrl, String label, IconData icon,
      {bool obscure = false, TextInputType type = TextInputType.text}) {
    return TextField(
      controller: ctrl, obscureText: obscure, keyboardType: type,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDeco(label, icon),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60),
        prefixIcon: Icon(icon, color: const Color(0xFFE94560)),
        filled: true, fillColor: const Color(0xFF1A1A2E),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      );
}

// ─── FORM PRODUCTO ───────────────────────────────────────────────
class _ProductoForm extends StatefulWidget {
  final Map<String, dynamic>? producto;
  final VoidCallback onGuardado;
  const _ProductoForm({this.producto, required this.onGuardado});

  @override
  State<_ProductoForm> createState() => _ProductoFormState();
}

class _ProductoFormState extends State<_ProductoForm> {
  final _nombreCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  String _categoria = 'Platos';
  bool _loading = false;
  File? _imagenSeleccionada;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.producto != null) {
      _nombreCtrl.text = widget.producto!['nombre'] ?? '';
      _descCtrl.text = widget.producto!['descripcion'] ?? '';
      _precioCtrl.text = widget.producto!['precio'].toString();
      _categoria = widget.producto!['categoria'] ?? 'Platos';
    }
  }

  Future<void> _seleccionarImagen() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _imagenSeleccionada = File(picked.path));
  }

  Future<void> _guardar() async {
    if (_nombreCtrl.text.isEmpty || _precioCtrl.text.isEmpty) return;
    setState(() => _loading = true);
    try {
      final fields = {
        'nombre': _nombreCtrl.text.trim(),
        'descripcion': _descCtrl.text.trim(),
        'precio': _precioCtrl.text.trim(),
        'categoria': _categoria,
        'disponible': 'true',
      };
      if (widget.producto != null) {
        await ApiService.putMultipart(
            '/api/admin/productos/${widget.producto!['id']}', fields, _imagenSeleccionada);
      } else {
        await ApiService.postMultipart('/api/admin/productos', fields, _imagenSeleccionada);
      }
      widget.onGuardado();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al guardar'), backgroundColor: Colors.red));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(widget.producto != null ? 'Editar Producto' : 'Nuevo Producto',
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          // Selector de imagen
          GestureDetector(
            onTap: _seleccionarImagen,
            child: Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE94560).withAlpha(100)),
              ),
              child: _imagenSeleccionada != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_imagenSeleccionada!, fit: BoxFit.cover))
                  : widget.producto?['imagenUrl'] != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                              ApiService.fixImageUrl(widget.producto!['imagenUrl']),
                              fit: BoxFit.cover))
                      : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.add_photo_alternate, color: Color(0xFFE94560), size: 40),
                          SizedBox(height: 8),
                          Text('Toca para agregar imagen',
                              style: TextStyle(color: Colors.white38)),
                        ]),
            ),
          ),
          const SizedBox(height: 12),
          _campo(_nombreCtrl, 'Nombre', Icons.fastfood),
          const SizedBox(height: 12),
          _campo(_descCtrl, 'Descripción', Icons.description),
          const SizedBox(height: 12),
          _campo(_precioCtrl, 'Precio', Icons.attach_money, type: TextInputType.number),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _categoria,
            dropdownColor: const Color(0xFF1A1A2E),
            decoration: _inputDeco('Categoría', Icons.category),
            items: ['Platos', 'Bebidas', 'Postres', 'Entradas'].map((c) =>
                DropdownMenuItem(value: c,
                    child: Text(c, style: const TextStyle(color: Colors.white)))).toList(),
            onChanged: (v) => setState(() => _categoria = v!),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity, height: 50,
            child: ElevatedButton(
              onPressed: _loading ? null : _guardar,
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE94560),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: _loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Guardar', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _campo(TextEditingController ctrl, String label, IconData icon,
      {TextInputType type = TextInputType.text}) {
    return TextField(
      controller: ctrl, keyboardType: type,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDeco(label, icon),
    );
  }

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white60),
        prefixIcon: Icon(icon, color: const Color(0xFFE94560)),
        filled: true, fillColor: const Color(0xFF1A1A2E),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      );
}
