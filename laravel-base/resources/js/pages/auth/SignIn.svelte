<script>
    import { useForm } from '@inertiajs/svelte';
    
    let form = useForm({
        email: '',
        password: '',
        remember: false
    });
    
    function handleSubmit() {
        $form.post('/login', {
            onFinish: () => {
                if ($form.hasErrors) {
                    $form.reset('password');
                }
            }
        });
    }
</script>

<svelte:head>
    <title>Sign In</title>
</svelte:head>

<div class="min-h-screen flex items-center justify-center bg-gradient-to-br from-blue-50 to-indigo-100 px-4">
    <div class="max-w-md w-full">
        <div class="bg-white rounded-2xl shadow-xl p-8">
            <div class="text-center mb-8">
                <h1 class="text-3xl font-bold text-gray-900">Welcome Back</h1>
                <p class="text-gray-600 mt-2">Sign in to your account</p>
            </div>
            
            <form onsubmit={handleSubmit} class="space-y-6">
                <div>
                    <label for="email" class="block text-sm font-medium text-gray-700 mb-2">
                        Email Address
                    </label>
                    <input
                        id="email"
                        type="email"
                        bind:value={$form.email}
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent transition"
                        placeholder="you@example.com"
                        required
                    />
                    {#if $form.errors.email}
                        <p class="mt-1 text-sm text-red-600">{$form.errors.email}</p>
                    {/if}
                </div>
                
                <div>
                    <label for="password" class="block text-sm font-medium text-gray-700 mb-2">
                        Password
                    </label>
                    <input
                        id="password"
                        type="password"
                        bind:value={$form.password}
                        class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-indigo-500 focus:border-transparent transition"
                        placeholder="••••••••"
                        required
                    />
                    {#if $form.errors.password}
                        <p class="mt-1 text-sm text-red-600">{$form.errors.password}</p>
                    {/if}
                </div>
                
                <div class="flex items-center justify-between">
                    <label class="flex items-center">
                        <input
                            type="checkbox"
                            bind:checked={$form.remember}
                            class="w-4 h-4 text-indigo-600 border-gray-300 rounded focus:ring-indigo-500"
                        />
                        <span class="ml-2 text-sm text-gray-600">Remember me</span>
                    </label>
                    
                    <a href="/forgot-password" class="text-sm text-indigo-600 hover:text-indigo-500">
                        Forgot password?
                    </a>
                </div>
                
                <button
                    type="submit"
                    disabled={$form.processing}
                    class="w-full bg-indigo-600 text-white py-3 px-4 rounded-lg font-medium hover:bg-indigo-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 transition disabled:opacity-50 disabled:cursor-not-allowed"
                >
                    {$form.processing ? 'Signing in...' : 'Sign In'}
                </button>
            </form>
            
            <p class="mt-6 text-center text-sm text-gray-600">
                Don't have an account?
                <a href="/register" class="text-indigo-600 hover:text-indigo-500 font-medium">
                    Sign up
                </a>
            </p>
        </div>
    </div>
</div>
