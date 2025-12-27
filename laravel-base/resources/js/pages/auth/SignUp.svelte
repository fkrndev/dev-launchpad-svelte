<script>
    import { useForm } from "@inertiajs/svelte";

    let form = useForm({
        name: "",
        email: "",
        password: "",
        password_confirmation: "",
    });

    function handleSubmit() {
        $form.post("/register", {
            onFinish: () => {
                if ($form.hasErrors) {
                    $form.reset("password", "password_confirmation");
                }
            },
        });
    }
</script>

<svelte:head>
    <title>Sign Up</title>
</svelte:head>

<div
    class="min-h-screen flex items-center justify-center bg-gradient-to-br from-purple-50 to-pink-100 px-4"
>
    <div class="max-w-md w-full">
        <div class="bg-white rounded-2xl shadow-xl p-8">
            <div class="text-center mb-8">
                <h1 class="text-3xl font-bold text-gray-900">Create Account</h1>
                <p class="text-gray-600 mt-2">Join us today</p>
            </div>

            <form onsubmit={handleSubmit} class="space-y-6">
                <div>
                    <label
                        for="name"
                        class="block text-sm font-medium text-gray-700 mb-2"
                    >
                        Full Name
                    </label>
                    <input
                        id="name"
                        type="text"
                        bind:value={$form.name}
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-transparent transition"
                        placeholder="John Doe"
                        required
                    />
                    {#if $form.errors.name}
                        <p class="mt-1 text-sm text-red-600">
                            {$form.errors.name}
                        </p>
                    {/if}
                </div>

                <div>
                    <label
                        for="email"
                        class="block text-sm font-medium text-gray-700 mb-2"
                    >
                        Email Address
                    </label>
                    <input
                        id="email"
                        type="email"
                        bind:value={$form.email}
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-transparent transition"
                        placeholder="you@example.com"
                        required
                    />
                    {#if $form.errors.email}
                        <p class="mt-1 text-sm text-red-600">
                            {$form.errors.email}
                        </p>
                    {/if}
                </div>

                <div>
                    <label
                        for="password"
                        class="block text-sm font-medium text-gray-700 mb-2"
                    >
                        Password
                    </label>
                    <input
                        id="password"
                        type="password"
                        bind:value={$form.password}
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-transparent transition"
                        placeholder="••••••••"
                        required
                    />
                    {#if $form.errors.password}
                        <p class="mt-1 text-sm text-red-600">
                            {$form.errors.password}
                        </p>
                    {/if}
                </div>

                <div>
                    <label
                        for="password_confirmation"
                        class="block text-sm font-medium text-gray-700 mb-2"
                    >
                        Confirm Password
                    </label>
                    <input
                        id="password_confirmation"
                        type="password"
                        bind:value={$form.password_confirmation}
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-transparent transition"
                        placeholder="••••••••"
                        required
                    />
                </div>

                <button
                    type="submit"
                    disabled={$form.processing}
                    class="w-full bg-purple-600 text-white py-3 px-4 rounded-lg font-medium hover:bg-purple-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-purple-500 transition disabled:opacity-50 disabled:cursor-not-allowed"
                >
                    {$form.processing ? "Creating account..." : "Sign Up"}
                </button>
            </form>

            <p class="mt-6 text-center text-sm text-gray-600">
                Already have an account?
                <a
                    href="/login"
                    class="text-purple-600 hover:text-purple-500 font-medium"
                >
                    Sign in
                </a>
            </p>
        </div>
    </div>
</div>
