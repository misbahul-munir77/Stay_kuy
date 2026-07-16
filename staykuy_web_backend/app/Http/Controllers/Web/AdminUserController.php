<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;

class AdminUserController extends Controller
{
    public function index()
    {
        $users = User::orderBy('created_at', 'desc')->get();
        return view('admin.users.index', compact('users'));
    }

    public function toggleBlock($uid)
    {
        $user = User::findOrFail($uid);
        $user->is_blocked = !$user->is_blocked;
        $user->save();

        $status = $user->is_blocked ? 'diblokir' : 'diaktifkan kembali';
        return back()->with('success', "Pengguna {$user->name} berhasil $status.");
    }
}
