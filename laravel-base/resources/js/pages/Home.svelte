<script>
    import { router } from "@inertiajs/svelte";

    let { user } = $props();

    function handleLogout() {
        router.post("/logout");
    }
</script>

<svelte:head>
    <title>Home</title>
</svelte:head>

<div
    class="min-h-screen bg-gradient-to-br from-indigo-500 via-purple-500 to-pink-500"
>
    <nav class="bg-white shadow-lg">
        <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div class="flex justify-between items-center h-16">
                <div class="flex items-center">
                    <h1 class="text-2xl font-bold text-gray-900">
                        Laravel + Inertia + Svelte
                    </h1>
                </div>
                <div class="flex items-center space-x-4">
                    <span class="text-gray-700"
                        >Welcome, <strong>{user.name}</strong></span
                    >
                    <button
                        onclick={handleLogout}
                        class="bg-red-600 text-white px-6 py-2 rounded-lg font-medium hover:bg-red-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-red-500 transition"
                    >
                        Logout
                    </button>
                </div>
            </div>
        </div>
    </nav>

    <main class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-12">
        <div class="bg-white rounded-2xl shadow-2xl p-12 text-center">
            <div class="mb-8">
                <div
                    class="inline-flex items-center justify-center w-24 h-24 bg-gradient-to-br from-indigo-500 to-purple-600 rounded-full mb-6"
                >
                    <svg
                        class="w-12 h-12 text-white"
                        fill="none"
                        stroke="currentColor"
                        viewBox="0 0 24 24"
                    >
                        <path
                            stroke-linecap="round"
                            stroke-linejoin="round"
                            stroke-width="2"
                            d="M5 3v4M3 5h4M6 17v4m-2-2h4m5-16l2.286 6.857L21 12l-5.714 2.143L13 21l-2.286-6.857L5 12l5.714-2.143L13 3z"
                        ></path>
                    </svg>
                </div>
                <h1 class="text-5xl font-bold text-gray-900 mb-4">
                    Hello World! 👋
                </h1>
                <p class="text-xl text-gray-600 mb-8">
                    Welcome to your Laravel + Inertia.js + Svelte application
                    with Sanctum authentication
                </p>
            </div>

            <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mt-12">
                <div
                    class="p-6 bg-gradient-to-br from-blue-50 to-indigo-50 rounded-xl"
                >
                    <div class="text-3xl mb-3">🚀</div>
                    <h3 class="text-lg font-semibold text-gray-900 mb-2">
                        Laravel 12
                    </h3>
                    <p class="text-gray-600 text-sm">Powerful PHP framework</p>
                </div>

                <div
                    class="p-6 bg-gradient-to-br from-purple-50 to-pink-50 rounded-xl"
                >
                    <div class="text-3xl mb-3">⚡</div>
                    <h3 class="text-lg font-semibold text-gray-900 mb-2">
                        Inertia.js
                    </h3>
                    <p class="text-gray-600 text-sm">
                        Modern monolith approach
                    </p>
                </div>

                <div
                    class="p-6 bg-gradient-to-br from-orange-50 to-red-50 rounded-xl"
                >
                    <div class="text-3xl mb-3">🎨</div>
                    <h3 class="text-lg font-semibold text-gray-900 mb-2">
                        Svelte 5
                    </h3>
                    <p class="text-gray-600 text-sm">Reactive UI framework</p>
                </div>
            </div>

            <div
                class="mt-12 p-6 bg-gradient-to-r from-green-50 to-teal-50 rounded-xl"
            >
                <h3 class="text-lg font-semibold text-gray-900 mb-2">
                    🔐 Sanctum Authentication
                </h3>
                <p class="text-gray-600 text-sm">
                    Session-based authentication with CSRF protection
                </p>
            </div>
        </div>
    </main>
</div>
