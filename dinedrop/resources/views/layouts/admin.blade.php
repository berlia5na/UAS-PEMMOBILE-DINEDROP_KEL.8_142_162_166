<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin DineDrop - @yield('title')</title>
    @vite(['resources/css/app.css', 'resources/js/app.js'])
    <script src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js" defer></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        [x-cloak] { display: none !important; }
    </style>
</head>
<body class="bg-gray-900 text-gray-100 font-sans antialiased">
    <div class="flex h-screen overflow-hidden" x-data="{ sidebarOpen: true }">
        <!-- Sidebar -->
        <aside class="bg-gray-800 border-r border-gray-700 transition-all duration-300 overflow-y-auto" 
               :class="sidebarOpen ? 'w-64' : 'w-20'">
            <div class="p-6 flex items-center justify-between">
                <span class="text-xl font-bold text-rose-500" x-show="sidebarOpen">DineDrop</span>
                <button @click="sidebarOpen = !sidebarOpen" class="text-gray-400 hover:text-white">
                    <i class="fas fa-bars"></i>
                </button>
            </div>
            
            <nav class="mt-6 px-4 space-y-2">
                <a href="{{ route('admin.dashboard') }}" class="flex items-center p-3 rounded-lg hover:bg-gray-700 {{ request()->routeIs('admin.dashboard') ? 'bg-gray-700 text-white' : 'text-gray-400' }}">
                    <i class="fas fa-th-large w-6"></i>
                    <span class="ml-3" x-show="sidebarOpen">Dashboard</span>
                </a>
                <a href="{{ route('admin.meja.index') }}" class="flex items-center p-3 rounded-lg hover:bg-gray-700 {{ request()->routeIs('admin.meja.*') ? 'bg-gray-700 text-white' : 'text-gray-400' }}">
                    <i class="fas fa-table w-6"></i>
                    <span class="ml-3" x-show="sidebarOpen">Kelola Meja</span>
                </a>
                <a href="{{ route('admin.bundling.index') }}" class="flex items-center p-3 rounded-lg hover:bg-gray-700 {{ request()->routeIs('admin.bundling.*') ? 'bg-gray-700 text-white' : 'text-gray-400' }}">
                    <i class="fas fa-box-open w-6"></i>
                    <span class="ml-3" x-show="sidebarOpen">Paket Bundling</span>
                </a>
                <a href="{{ route('admin.reservasi.index') }}" class="flex items-center p-3 rounded-lg hover:bg-gray-700 {{ request()->routeIs('admin.reservasi.*') ? 'bg-gray-700 text-white' : 'text-gray-400' }}">
                    <i class="fas fa-calendar-alt w-6"></i>
                    <span class="ml-3" x-show="sidebarOpen">Reservasi</span>
                </a>
                <a href="{{ route('admin.payment.index') }}" class="flex items-center p-3 rounded-lg hover:bg-gray-700 {{ request()->routeIs('admin.payment.*') ? 'bg-gray-700 text-white' : 'text-gray-400' }}">
                    <i class="fas fa-wallet w-6"></i>
                    <span class="ml-3" x-show="sidebarOpen">Pembayaran</span>
                </a>
                <a href="{{ route('admin.customer.index') }}" class="flex items-center p-3 rounded-lg hover:bg-gray-700 {{ request()->routeIs('admin.customer.*') ? 'bg-gray-700 text-white' : 'text-gray-400' }}">
                    <i class="fas fa-users w-6"></i>
                    <span class="ml-3" x-show="sidebarOpen">Customer</span>
                </a>
            </nav>

            <div class="absolute bottom-0 w-full p-6 border-t border-gray-700">
                <form action="{{ route('admin.logout') }}" method="POST">
                    @csrf
                    <button type="submit" class="flex items-center text-gray-400 hover:text-rose-400 w-full">
                        <i class="fas fa-sign-out-alt w-6"></i>
                        <span class="ml-3" x-show="sidebarOpen">Logout</span>
                    </button>
                </form>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="flex-1 overflow-y-auto bg-gray-900">
            <header class="bg-gray-800 border-b border-gray-700 p-4 sticky top-0 z-10 flex justify-between items-center">
                <h2 class="text-xl font-semibold">@yield('title')</h2>
                <div class="flex items-center">
                    <span class="mr-4 text-sm text-gray-400">Admin</span>
                    <div class="w-8 h-8 rounded-full bg-rose-500 flex items-center justify-center">
                        <i class="fas fa-user text-white text-xs"></i>
                    </div>
                </div>
            </header>

            <div class="p-8">
                @if(session('success'))
                    <div class="bg-green-500/20 border border-green-500 text-green-100 p-4 rounded-lg mb-6 flex items-center">
                        <i class="fas fa-check-circle mr-3"></i>
                        {{ session('success') }}
                    </div>
                @endif

                @if(session('error'))
                    <div class="bg-rose-500/20 border border-rose-500 text-rose-100 p-4 rounded-lg mb-6 flex items-center">
                        <i class="fas fa-exclamation-circle mr-3"></i>
                        {{ session('error') }}
                    </div>
                @endif

                @yield('content')
            </div>
        </main>
    </div>
</body>
</html>
