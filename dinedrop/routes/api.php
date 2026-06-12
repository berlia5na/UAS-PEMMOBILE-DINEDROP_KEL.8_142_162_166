<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\BundlingController;
use App\Http\Controllers\MejaController;
use App\Http\Controllers\PaymentController;
use App\Http\Controllers\ReservasiController;
use App\Http\Controllers\Admin\AdminAuthController;
use App\Http\Controllers\Admin\AdminBundlingController;
use App\Http\Controllers\Admin\AdminMejaController;
use App\Http\Controllers\Admin\AdminReservasiController;
use Illuminate\Support\Facades\Route;

// =====================
// PUBLIC ROUTES
// =====================
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login',    [AuthController::class, 'login']);

// Meja — public
Route::get('/meja',      [MejaController::class, 'index']);
Route::get('/meja/{id}', [MejaController::class, 'show']);

// Bundling — public
Route::get('/bundling',      [BundlingController::class, 'index']);
Route::get('/bundling/{id}', [BundlingController::class, 'show']);

// =====================
// CUSTOMER PROTECTED
// =====================
Route::middleware('auth:sanctum')->group(function () {
    // Auth
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me',      [AuthController::class, 'me']);

    // Cek meja tersedia
    Route::get('/meja/tersedia', [ReservasiController::class, 'mejaTersedia']);

    // Reservasi CRUD
    Route::get('/reservasi',         [ReservasiController::class, 'index']);
    Route::post('/reservasi',        [ReservasiController::class, 'store']);
    Route::get('/reservasi/{id}',    [ReservasiController::class, 'show']);
    Route::put('/reservasi/{id}',    [ReservasiController::class, 'update']);
    Route::delete('/reservasi/{id}', [ReservasiController::class, 'destroy']);

    // Payment
    Route::get('/payment',                    [PaymentController::class, 'index']);
    Route::post('/payment',                   [PaymentController::class, 'store']);
    Route::get('/payment/{id}',               [PaymentController::class, 'show']);
    Route::post('/payment/{id}/upload-bukti', [PaymentController::class, 'uploadBukti']);
});

// =====================
// ADMIN ROUTES
// =====================
Route::prefix('admin')->group(function () {
    // Auth admin — public
    Route::post('/login', [AdminAuthController::class, 'login']);

    // Admin protected
    Route::middleware(['auth:sanctum', \App\Http\Middleware\CheckAdmin::class])->group(function () {
        // Auth
        Route::post('/logout', [AdminAuthController::class, 'logout']);
        Route::get('/me',      [AdminAuthController::class, 'me']);

        // Dashboard
        Route::get('/dashboard', [AdminReservasiController::class, 'dashboard']);

        // Kelola Meja
        Route::get('/meja',         [AdminMejaController::class, 'index']);
        Route::post('/meja',        [AdminMejaController::class, 'store']);
        Route::put('/meja/{id}',    [AdminMejaController::class, 'update']);
        Route::delete('/meja/{id}', [AdminMejaController::class, 'destroy']);

        // Kelola Bundling
        Route::get('/bundling',         [AdminBundlingController::class, 'index']);
        Route::post('/bundling',        [AdminBundlingController::class, 'store']);
        Route::put('/bundling/{id}',    [AdminBundlingController::class, 'update']);
        Route::delete('/bundling/{id}', [AdminBundlingController::class, 'destroy']);

        // Kelola Reservasi
        Route::get('/reservasi',             [AdminReservasiController::class, 'index']);
        Route::put('/reservasi/{id}/status', [AdminReservasiController::class, 'updateStatus']);
    });
});