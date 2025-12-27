<script>
    import { useForm } from "@inertiajs/svelte";

    let { token, email } = $props();

    let form = useForm({
        token: token,
        email: email,
        password: "",
        password_confirmation: "",
    });

    function handleSubmit() {
        $form.post("/reset-password", {
            onFinish: () => {
                if ($form.hasErrors) {
                    $form.reset("password", "password_confirmation");
                }
            },
        });
    }
</script>

<svelte:head>
    <title>Reset Password</title>
</svelte:head>

<div
    class="min-h-screen flex items-center justify-center bg-gradient-to-br from-orange-50 to-amber-100 px-4"
>
    <div class="max-w-md w-full">
        <div class="bg-white rounded-2xl shadow-xl p-8">
            <div class="text-center mb-8">
                <h1 class="text-3xl font-bold text-gray-900">Reset Password</h1>
                <p class="text-gray-600 mt-2">Enter your new password</p>
            </div>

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
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-transparent transition bg-gray-50"
                        readonly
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
                        New Password
                    </label>
                    <input
                        id="password"
                        type="password"
                        bind:value={$form.password}
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-transparent transition"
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
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-transparent transition"
                        placeholder="••••••••"
                        required
                    />
                </div>

                <button
                    type="submit"
                    disabled={$form.processing}
                    class="w-full bg-orange-600 text-white py-3 px-4 rounded-lg font-medium hover:bg-orange-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500 transition disabled:opacity-50 disabled:cursor-not-allowed"
                >
                    {$form.processing ? "Resetting..." : "Reset Password"}
                </button>
            </form>
        </div>
    </div>
</div>
