<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;

class ProductController extends Controller
{
    // 1. READ (Ambil Semua Data)
    public function index() {
        $products = Product::all();
        return response()->json($products, 200);
    }

    // 2. CREATE (Tambah Data Baru)
    public function store(Request $request) {
        $product = Product::create($request->all());
        return response()->json($product, 201); // 201 artinya Created
    }

    // 3. SHOW (Ambil Satu Data Berdasarkan ID)
    public function show($id) {
        $product = Product::find($id);
        if($product) {
            return response()->json($product, 200);
        }
        return response()->json(['message' => 'Produk tidak ditemukan'], 404);
    }

    // 4. UPDATE (Ubah Data)
    public function update(Request $request, $id) {
        $product = Product::find($id);
        if($product) {
            $product->update($request->all());
            return response()->json($product, 200);
        }
        return response()->json(['message' => 'Produk gagal diupdate'], 404);
    }

    // 5. DELETE (Hapus Data)
    public function destroy($id) {
        $product = Product::find($id);
        if($product) {
            $product->delete();
            return response()->json(['message' => 'Produk berhasil dihapus'], 200);
        }
        return response()->json(['message' => 'Produk tidak ditemukan'], 404);
    }
}