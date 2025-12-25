<?php

namespace App\Http\Controllers;

use App\Models\Course;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class CourseController extends Controller
{
    /**
     * GET: Tampilkan semua data (INDEX)
     */
    public function index()
    {
        // Mengambil data urut dari yang terbaru
        $courses = Course::latest()->get();

        return response()->json([
            'message' => 'List data courses',
            'data' => $courses
        ], 200);
    }

    /**
     * POST: Simpan data baru (CREATE)
     */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'description' => 'required|string',
            'price' => 'required|numeric',
            'category' => 'nullable|string', // Opsional kategori
        ]);

        $user = auth()->user();

        $course = Course::create([
            'title' => $validated['title'],
            'description' => $validated['description'],
            'price' => $validated['price'],
            'category' => $request->category ?? 'General', // Default value
            'user_id' => $user->id,
        ]);

        return response()->json([
            'message' => 'Course berhasil dibuat',
            'data' => $course
        ], 201);
    }

    /**
     * PUT: Update data berdasarkan ID (EDIT)
     */
    public function update(Request $request, $id)
    {
        $course = Course::find($id);

        if (!$course) {
            return response()->json(['message' => 'Course tidak ditemukan'], 404);
        }

        // Cek apakah user yang edit adalah pemilik data
        if ($course->user_id != auth()->id()) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'description' => 'required|string',
            'price' => 'required|numeric',
            'category' => 'nullable|string',
        ]);

        $course->update($validated);

        return response()->json([
            'message' => 'Course berhasil diupdate',
            'data' => $course
        ], 200);
    }

    /**
     * DELETE: Hapus data berdasarkan ID (DELETE)
     */
    public function destroy($id)
    {
        $course = Course::find($id);

        if (!$course) {
            return response()->json(['message' => 'Course tidak ditemukan'], 404);
        }

        if ($course->user_id != auth()->id()) {
            return response()->json(['message' => 'Unauthorized'], 403);
        }

        $course->delete();

        return response()->json([
            'message' => 'Course berhasil dihapus'
        ], 200);
    }
}