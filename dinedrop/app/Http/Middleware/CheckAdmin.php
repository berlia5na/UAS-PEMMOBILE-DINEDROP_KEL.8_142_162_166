<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class CheckAdmin extends \Illuminate\Auth\Middleware\Authenticate
{
    public function handle($request, Closure $next, ...$guards)
    {
        $user = $request->user();

        if (! $user || ! ($user instanceof \App\Models\Admin)) {
            return response()->json([
                'message' => 'Unauthorized. Akses khusus admin.',
            ], 403);
        }

        if (! $user->is_active) {
            return response()->json([
                'message' => 'Akun admin tidak aktif.',
            ], 403);
        }

        return $next($request);
    }
}