<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AdminWeb\AuthController;
use App\Http\Controllers\AdminWeb\DashboardController;
use App\Http\Controllers\AdminWeb\MejaController;
use App\Http\Controllers\AdminWeb\BundlingController;
use App\Http\Controllers\AdminWeb\ReservasiController;
use App\Http\Controllers\AdminWeb\PaymentController;
use App\Http\Controllers\AdminWeb\CustomerController;

Route::get('/', function () {
    return redirect()->route('admin.login');
});

// ADMIN ROUTES
Route::prefix('admin')->name('admin.')->group(function () {
    // Guest Routes
    Route::middleware('guest:admin')->group(function () {
        Route::get('login', [AuthController::class, 'showLoginForm'])->name('login');
        Route::post('login', [AuthController::class, 'login'])->name('login.post');
    });

    // Protected Routes
    Route::middleware('auth:admin')->group(function () {
        Route::post('logout', [AuthController::class, 'logout'])->name('logout');
        
        Route::get('dashboard', [DashboardController::class, 'index'])->name('dashboard');
        
        Route::resource('meja', MejaController::class);
        Route::resource('bundling', BundlingController::class);
        Route::resource('customer', CustomerController::class)->only(['index']);
        
        Route::resource('reservasi', ReservasiController::class)->only(['index', 'show', 'update']);
        Route::resource('payment', PaymentController::class)->only(['index', 'show', 'update']);
    });
});
