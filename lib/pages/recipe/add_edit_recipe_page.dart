import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import '../../data.dart';

class AddEditRecipePage extends StatefulWidget {
  final UserRecipe? recipe;
  final void Function(UserRecipe recipe) onSave;

  const AddEditRecipePage({
    super.key,
    this.recipe,
    required this.onSave,
  });

  @override
  State<AddEditRecipePage> createState() => _AddEditRecipePageState();
}

class _AddEditRecipePageState extends State<AddEditRecipePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _durationCtrl;
  late TextEditingController _porsiCtrl;

  String _selectedCategory = 'Makan Siang';
  String _tingkatKesulitan = 'Mudah';
  String _status = 'draft';
  String _imageDataUrl = ''; // base64 data URL for web

  List<TextEditingController> _bahanCtrls = [];
  List<TextEditingController> _langkahCtrls = [];

  final List<String> _categories = CATEGORIES.map((c) => c.label).toList();
  final List<String> _kesulitanOptions = ['Mudah', 'Sedang', 'Sulit'];

  bool get _isEdit => widget.recipe != null;

  @override
  void initState() {
    super.initState();
    final r = widget.recipe;
    _nameCtrl = TextEditingController(text: r?.name ?? '');
    _descCtrl = TextEditingController(text: r?.description ?? '');
    _durationCtrl = TextEditingController(text: r != null ? '${r.duration}' : '30');
    _porsiCtrl = TextEditingController(text: r != null ? '${r.porsi}' : '2');
    _selectedCategory = r?.category ?? 'Makan Siang';
    _tingkatKesulitan = r?.tingkatKesulitan ?? 'Mudah';
    _status = r?.status ?? 'draft';
    _imageDataUrl = r?.imageUrl ?? '';

    final bahanList = (r?.bahan.isNotEmpty == true) ? r!.bahan : [''];
    _bahanCtrls = bahanList.map((b) => TextEditingController(text: b)).toList();

    final langkahList = (r?.langkah.isNotEmpty == true) ? r!.langkah : [''];
    _langkahCtrls = langkahList.map((l) => TextEditingController(text: l)).toList();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _durationCtrl.dispose();
    _porsiCtrl.dispose();
    for (final c in _bahanCtrls) c.dispose();
    for (final c in _langkahCtrls) c.dispose();
    super.dispose();
  }

  // ── Photo Picker (Web) ───────────────────────────────────────────────────

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final base64String = base64Encode(bytes);
        final mimeType = pickedFile.mimeType ?? 'image/jpeg';
        final dataUrl = 'data:$mimeType;base64,$base64String';
        
        setState(() {
          _imageDataUrl = dataUrl;
        });
      }
    } catch (e) {
      debugPrint("Gagal memilih gambar: $e");
    }
  }

  // ── Bahan & Langkah helpers ───────────────────────────────────────────────

  void _addBahan() => setState(() => _bahanCtrls.add(TextEditingController()));
  void _removeBahan(int i) {
    if (_bahanCtrls.length <= 1) return;
    setState(() {
      _bahanCtrls[i].dispose();
      _bahanCtrls.removeAt(i);
    });
  }

  void _addLangkah() => setState(() => _langkahCtrls.add(TextEditingController()));
  void _removeLangkah(int i) {
    if (_langkahCtrls.length <= 1) return;
    setState(() {
      _langkahCtrls[i].dispose();
      _langkahCtrls.removeAt(i);
    });
  }

  // ── Save ─────────────────────────────────────────────────────────────────

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final bahan = _bahanCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
    final langkah = _langkahCtrls.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();

    final recipe = UserRecipe(
      id: widget.recipe?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      category: _selectedCategory,
      imageUrl: _imageDataUrl,
      duration: int.tryParse(_durationCtrl.text.trim()) ?? 0,
      porsi: int.tryParse(_porsiCtrl.text.trim()) ?? 2,
      tingkatKesulitan: _tingkatKesulitan,
      kalori: 0,
      description: _descCtrl.text.trim(),
      bahan: bahan,
      langkah: langkah,
      status: _status,
    );

    if (_status == 'published') {
      _showPublishInfo(recipe);
    } else {
      widget.onSave(recipe);
      Navigator.pop(context);
    }
  }

  void _showPublishInfo(UserRecipe recipe) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Resep Dipublikasi 🎉',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        content: const Text(
          'Resep kamu akan langsung terlihat oleh pengguna lain dari perangkat mereka. Pastikan resep sudah lengkap sebelum dipublikasi!',
          style: TextStyle(fontSize: 13, height: 1.6, color: Color(0xFF72706d)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF9b9b9b))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onSave(recipe);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2b8905),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Publikasikan',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back, color: Color(0xFF1a1a1a)),
        ),
        title: Text(
          _isEdit ? 'Edit Resep' : 'Buat Resep',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1a1a1a)),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: GestureDetector(
              onTap: _save,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFf28a3f),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Simpan',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Photo Picker ───────────────────────────────────────────
              _buildPhotoPicker(),
              const SizedBox(height: 22),

              // ── Nama Resep ─────────────────────────────────────────────
              _buildLabel('Nama Resep *'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _nameCtrl,
                hint: 'Contoh: Nasi Goreng Spesial',
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 18),

              // ── Kategori ───────────────────────────────────────────────
              _buildLabel('Kategori'),
              const SizedBox(height: 8),
              _buildDropdown(),
              const SizedBox(height: 18),

              // ── Waktu + Porsi ──────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Waktu (menit) *'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _durationCtrl,
                          hint: '30',
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Porsi'),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _porsiCtrl,
                          hint: '2',
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // ── Tingkat Kesulitan ──────────────────────────────────────
              _buildLabel('Tingkat Kesulitan'),
              const SizedBox(height: 10),
              Row(
                children: _kesulitanOptions.map((opt) {
                  final isSelected = _tingkatKesulitan == opt;
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => _tingkatKesulitan = opt),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFf28a3f) : Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isSelected ? const Color(0xFFf28a3f) : const Color(0xFFd9d9d9),
                          ),
                        ),
                        child: Text(
                          opt,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : const Color(0xFF9b9b9b),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // ── Deskripsi ──────────────────────────────────────────────
              _buildLabel('Deskripsi'),
              const SizedBox(height: 8),
              _buildTextField(
                controller: _descCtrl,
                hint: 'Ceritakan tentang resep ini...',
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // ── Bahan ──────────────────────────────────────────────────
              Row(
                children: [
                  _buildLabel('Bahan-bahan'),
                  const Spacer(),
                  GestureDetector(
                    onTap: _addBahan,
                    child: const Text('+ Tambah',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFf28a3f))),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ..._bahanCtrls.asMap().entries.map(
                (e) => _buildDynamicInput(
                  controller: e.value,
                  index: e.key,
                  hint: 'Bahan ${e.key + 1}',
                  onRemove: () => _removeBahan(e.key),
                ),
              ),
              const SizedBox(height: 24),

              // ── Langkah ────────────────────────────────────────────────
              Row(
                children: [
                  _buildLabel('Cara Membuat'),
                  const Spacer(),
                  GestureDetector(
                    onTap: _addLangkah,
                    child: const Text('+ Tambah',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFf28a3f))),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ..._langkahCtrls.asMap().entries.map(
                (e) => _buildDynamicInput(
                  controller: e.value,
                  index: e.key,
                  hint: 'Langkah ${e.key + 1}',
                  onRemove: () => _removeLangkah(e.key),
                  numbered: true,
                ),
              ),
              const SizedBox(height: 28),

              // ── Status ─────────────────────────────────────────────────
              _buildLabel('Status Resep'),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildStatusChip('draft', 'Draft', Icons.edit_outlined),
                  const SizedBox(width: 12),
                  _buildStatusChip('published', 'Publikasi', Icons.public_outlined),
                ],
              ),
              const SizedBox(height: 10),
              if (_status == 'published')
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFe8f5e1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF2b8905).withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Color(0xFF2b8905)),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Resep akan langsung terlihat oleh pengguna lain dari perangkat mereka.',
                          style: TextStyle(fontSize: 11, color: Color(0xFF2b8905), height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),

              // ── Save Button ────────────────────────────────────────────
              GestureDetector(
                onTap: _save,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFf28a3f),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFf28a3f).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _isEdit ? 'Simpan Perubahan' : 'Tambah Resep',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Photo Picker Widget ───────────────────────────────────────────────────

  Widget _buildPhotoPicker() {
    final hasImage = _imageDataUrl.isNotEmpty;
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 180,
        width: double.infinity,
        decoration: BoxDecoration(
          color: hasImage ? Colors.transparent : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFf28a3f).withValues(alpha: 0.5),
            width: 1.5,
            style: hasImage ? BorderStyle.none : BorderStyle.solid,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: hasImage
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _imageDataUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPhotoPlaceholder(),
                  ),
                  // Dark overlay + change photo hint
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.camera_alt, color: Colors.white, size: 28),
                        SizedBox(height: 6),
                        Text('Ganti Foto',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              )
            : _buildPhotoPlaceholder(),
      ),
    );
  }

  Widget _buildPhotoPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFf28a3f).withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.camera_alt, color: Color(0xFFf28a3f), size: 26),
        ),
        const SizedBox(height: 10),
        const Text(
          'Pilih Foto Resep',
          style: TextStyle(color: Color(0xFFf28a3f), fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap untuk memilih gambar',
          style: TextStyle(fontSize: 11, color: Colors.black.withValues(alpha: 0.35)),
        ),
      ],
    );
  }

  // ── Dropdown Kategori ────────────────────────────────────────────────────

  Widget _buildDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFe0e0e0)),
      ),
      child: DropdownButtonFormField<String>(
        value: _selectedCategory,
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        style: const TextStyle(fontSize: 13, color: Color(0xFF1a1a1a)),
        items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
        onChanged: (v) { if (v != null) setState(() => _selectedCategory = v); },
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Widget _buildLabel(String text) {
    return Text(text,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1a1a1a)));
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 13, color: Colors.black.withValues(alpha: 0.35)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFe0e0e0))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFe0e0e0))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFf28a3f), width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.red)),
      ),
      style: const TextStyle(fontSize: 13, color: Color(0xFF1a1a1a)),
    );
  }

  Widget _buildDynamicInput({
    required TextEditingController controller,
    required int index,
    required String hint,
    required VoidCallback onRemove,
    bool numbered = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          if (numbered)
            Container(
              width: 26,
              height: 26,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFf28a3f).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text('${index + 1}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFf28a3f))),
              ),
            ),
          Expanded(
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(fontSize: 12, color: Colors.black.withValues(alpha: 0.35)),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFe0e0e0))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFe0e0e0))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFf28a3f), width: 1.5)),
              ),
              style: const TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: const Color(0xFFfff0f0), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.close, size: 16, color: Color(0xFFff4444)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String value, String label, IconData icon) {
    final isSelected = _status == value;
    final color = value == 'published' ? const Color(0xFF2b8905) : const Color(0xFF9b9b9b);
    return GestureDetector(
      onTap: () => setState(() => _status = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? color : const Color(0xFFe0e0e0), width: isSelected ? 1.5 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? color : const Color(0xFF9b9b9b)),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? color : const Color(0xFF9b9b9b))),
          ],
        ),
      ),
    );
  }
}
