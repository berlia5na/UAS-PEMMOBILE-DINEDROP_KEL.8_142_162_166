<?php

namespace App\Http\Controllers;

use App\Models\Customer;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    // POST /api/register
    public function register(Request $request)
    {
        $request->validate([
            'nama'          => 'required|string|max:100',
            'email'         => 'required|email|max:150|unique:customers,email',
            'password'      => 'required|string|min:8|confirmed',
            'no_hp'         => 'nullable|string|max:15',
            'gender'        => 'nullable|in:L,P',
            'tanggal_lahir' => 'nullable|date',
        ]);

        $customer = Customer::create([
            'nama'          => $request->nama,
            'email'         => $request->email,
            'password'      => Hash::make($request->password),
            'no_hp'         => $request->no_hp,
            'gender'        => $request->gender,
            'tanggal_lahir' => $request->tanggal_lahir,
            'status'        => 'aktif',
        ]);

        $token = $customer->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message' => 'Registrasi berhasil',
            'token'   => $token,
            'user'    => $customer,
        ], 201);
    }

    // POST /api/login
    public function login(Request $request)
    {
        \Log::info('Login attempt for: ' . $request->email);
        
        $request->validate([
            'email'    => 'required|email',
            'password' => 'required|string',
        ]);

        \Log::info('Validation passed');

        $customer = Customer::where('email', $request->email)->first();

        if (! $customer || ! Hash::check($request->password, $customer->password)) {
            \Log::warning('Login failed: invalid credentials');
            throw ValidationException::withMessages([
                'email' => ['Email atau password salah.'],
            ]);
        }

        \Log::info('User found, deleting old tokens');

        try {
            $customer->tokens()->delete();
            \Log::info('Old tokens deleted');
            
            $token = $customer->createToken('auth_token')->plainTextToken;
            \Log::info('New token created');
        } catch (\Exception $e) {
            \Log::error('Error creating token: ' . $e->getMessage());
            return response()->json(['message' => 'Error creating token'], 500);
        }

        return response()->json([
            'message' => 'Login berhasil',
            'token'   => $token,
            'user'    => $customer,
        ]);
    }

    // POST /api/logout
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Logout berhasil',
        ]);
    }

    // GET /api/me
    public function me(Request $request)
    {
        return response()->json($request->user());
    }
}