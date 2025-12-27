<script>
    import { useForm } from "@inertiajs/svelte";

    let { status } = $props();

    let form = useForm({
        email: "",
    });

    function handleSubmit() {
        $form.post("/forgot-password");
    }
</script>

<svelte:head>
    <title>Forgot Password</title>
</svelte:head>

<div
    class="min-h-screen flex items-center justify-center bg-gradient-to-br from-green-50 to-teal-100 px-4"
>
    <div class="max-w-md w-full">
        <div class="bg-white rounded-2xl shadow-xl p-8">
            <div class="text-center mb-8">
                <h1 class="text-3xl font-bold text-gray-900">
                    Forgot Password?
                </h1>
                <p class="text-gray-600 mt-2">
                    No problem. Just let us know your email address and we will
                    email you a password reset link.
                </p>
            </div>

            {#if status}
                <div
                    class="mb-6 p-4 bg-green-50 border border-green-200 text-green-700 rounded-lg"
                >
                    {status}
                </div>
            {/if}

            <form onsubmit={handleSubmit} class="space-y-6">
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
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-teal-500 focus:border-transparent transition"
                        placeholder="you@example.com"
                        required
                    />
                    {#if $form.errors.email}
                        <p class="mt-1 text-sm text-red-600">
                            {$form.errors.email}
                        </p>
                    {/if}
                </div>

                <button
                    type="submit"
                    disabled={$form.processing}
                    class="w-full bg-teal-600 text-white py-3 px-4 rounded-lg font-medium hover:bg-teal-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-teal-500 transition disabled:opacity-50 disabled:cursor-not-allowed"
                >
                    {$form.processing
                        ? "Sending..."
                        : "Email Password Reset Link"}
                </button>
            </form>

            <p class="mt-6 text-center text-sm text-gray-600">
                Remember your password?
                <a
                    href="/login"
                    class="text-teal-600 hover:text-teal-500 font-medium"
                >
                    Sign in
                </a>
            </p>
        </div>
    </div>
</div>
