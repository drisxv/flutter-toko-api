import 'package:flutter/material.dart';
import 'package:flutter_2/bloc/produk_bloc.dart';
import 'package:flutter_2/model/produk.dart';
import 'package:flutter_2/ui/produk_page.dart';
import 'package:flutter_2/widget/warning_dialog.dart';

class ProdukForm extends StatefulWidget {
  Produk? produk;
  ProdukForm({Key? key, this.produk}) : super(key: key);

  @override
  _ProdukFormState createState() => _ProdukFormState();
}

class _ProdukFormState extends State<ProdukForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String judul = "TAMBAH PRODUK";
  String tombolSubmit = "SIMPAN";

  final _kodeProdukTextboxController = TextEditingController();
  final _namaProdukTextboxController = TextEditingController();
  final _hargaProdukTextboxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    isUpdate();
  }

  isUpdate() {
    if (widget.produk != null && widget.produk!.id != null) {
      setState(() {
        judul = "UBAH PRODUK";
        tombolSubmit = "UBAH";
        _kodeProdukTextboxController.text = widget.produk!.kodeProduk!;
        _namaProdukTextboxController.text = widget.produk!.namaProduk!;
        _hargaProdukTextboxController.text = widget.produk!.hargaProduk
            .toString();
      });
    } else {
      judul = "TAMBAH PRODUK";
      tombolSubmit = "SIMPAN";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _kodeProdukTextField(),
                _namaProdukTextField(),
                _hargaProdukTextField(),
                _buttonSubmit(),
              ],
            ),
          ),
        ),
      ),
    );
  } //Membuat Textbox Kode Produk

  Widget _kodeProdukTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Kode Produk"),
      keyboardType: TextInputType.text,
      controller: _kodeProdukTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Kode Produk harus diisi";
        }
        return null;
      },
    );
  } //Membuat Textbox Nama Produk

  Widget _namaProdukTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Nama Produk"),
      keyboardType: TextInputType.text,
      controller: _namaProdukTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Nama Produk harus diisi";
        }
        return null;
      },
    );
  }

  //Membuat Textbox Harga Produk
  Widget _hargaProdukTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Harga"),
      keyboardType: TextInputType.number,
      controller: _hargaProdukTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Harga harus diisi";
        }
        return null;
      },
    );
  }

  //Membuat Tombol Simpan/Ubah
  Widget _buttonSubmit() {
    return OutlinedButton(
      child: Text(tombolSubmit),
      onPressed: () {
        var validate = _formKey.currentState!.validate();
        if (validate) {
          if (!_isLoading) {
            if (widget.produk != null) {
              //kondisi update produk
              ubah();
            } else {
              //kondisi tambah produk
              simpan();
            }
          }
        }
      },
    );
  }

  Future<void> simpan() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final createProduk = Produk(id: null)
        ..kodeProduk = _kodeProdukTextboxController.text
        ..namaProduk = _namaProdukTextboxController.text
        ..hargaProduk = int.parse(_hargaProdukTextboxController.text);

      // Tunggu proses simpan selesai
      await ProdukBloc.addProduk(produk: createProduk);

      // Kalau sukses, baru pindah halaman
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (BuildContext context) => const ProdukPage(),
        ),
      );
    } catch (error) {
      // Kalau gagal, baru tampilkan dialog
      await showDialog(
        context: context,
        builder: (BuildContext context) => WarningDialog(
          description:
              "Simpan gagal, silakan coba lagi.\nError: ${error.toString()}",
        ),
      );
    } finally {
      // Matikan loading setelah semua proses (sukses / error)
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> ubah() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final updateProduk = Produk(id: widget.produk!.id)
        ..kodeProduk = _kodeProdukTextboxController.text
        ..namaProduk = _namaProdukTextboxController.text
        ..hargaProduk = int.parse(_hargaProdukTextboxController.text);
      print(
        'ID Produk yang akan diubah: ${updateProduk.id}, '
            '${updateProduk.kodeProduk}, '
            '${updateProduk.namaProduk}, '
            '${updateProduk.hargaProduk}',
      );

      // Tunggu proses update selesai
      await ProdukBloc.updateProduk(produk: updateProduk);

      // Kalau sukses baru pindah halaman
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (BuildContext context) => const ProdukPage(),
        ),
      );
    } catch (error) {
      // Kalau gagal baru tampilkan dialog
      await showDialog(
        context: context,
        builder: (BuildContext context) => WarningDialog(
          description:
              "Permintaan ubah data gagal, silakan coba lagi.\nError: ${error.toString()}",
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
