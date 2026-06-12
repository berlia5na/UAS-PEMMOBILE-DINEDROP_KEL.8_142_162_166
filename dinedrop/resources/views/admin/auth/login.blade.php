<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - DineDrop</title>
    @vite(['resources/css/app.css', 'resources/js/app.js'])
</head>
<body class="bg-gray-900 flex items-center justify-center h-screen font-sans antialiased">
    <div class="max-w-md w-full p-8 bg-gray-800 rounded-3xl border border-gray-700 shadow-2xl">
        <div class="text-center mb-10">
            <h1 class="text-3xl font-extrabold text-rose-500 mb-2">DineDrop</h1>
            <p class="text-gray-400">Admin Control Panel</p>
        </div>

        @if($errors->any())
            <div class="bg-rose-500/10 border border-rose-500 text-rose-500 p-3 rounded-xl mb-6 text-sm">
                {{ $errors->first() }}
            </div>
        @endif

        <form action="{{ route('admin.login.post') }}" method="POST" class="space-y-6">
            @csrf
            <div>
                <label class="block text-sm font-medium text-gray-400 mb-2">Email Address</label>
                <input type="email" name="email" required autofocus
                       class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-3 text-white focus:border-rose-500 focus:outline-none transition-colors">
            </div>

            <div>
                <label class="block text-sm font-medium text-gray-400 mb-2">Password</label>
                <input type="password" name="password" required
                       class="w-full bg-gray-900 border border-gray-700 rounded-xl px-4 py-3 text-white focus:border-rose-500 focus:outline-none transition-colors">
            </div>

            <button type="submit" class="w-full bg-rose-600 hover:bg-rose-700 text-white font-bold py-3 rounded-xl transition-all transform active:scale-95 shadow-lg shadow-rose-600/20">
                Masuk ke Dashboard
            </button>
        </form>

        <p class="mt-8 text-center text-xs text-gray-500">
            &copy; 2026 DineDrop Reservation. All rights reserved.
        </p>
    </div>
</body>
</html>
