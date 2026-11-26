<?php

namespace App\Providers;

use App\JwtUser;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Illuminate\Support\ServiceProvider;
use Throwable;

class AuthServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     *
     * @return void
     */
    public function register()
    {
        //
    }

    /**
     * Boot the authentication services for the application.
     *
     * @return void
     */
    public function boot()
    {
        // The JWT is issued by the separate auth backend and verified locally
        // using the shared JWT_SECRET. No lookup in the local users table is
        // needed: the identity comes from the verified token claims.
        $this->app['auth']->viaRequest('api', function ($request) {
            $header = $request->header('Authorization');

            if (!$header || !preg_match('/^Bearer\s+(.+)$/i', trim($header), $matches)) {
                return null;
            }

            $secret = env('JWT_SECRET');

            if (!$secret) {
                return null;
            }

            try {
                $claims = JWT::decode(trim($matches[1]), new Key($secret, 'HS256'));

                if (empty($claims->id)) {
                    return null;
                }

                return new JwtUser($claims->id, $claims->name ?? null, $claims->email ?? null);
            } catch (Throwable $e) {
                return null;
            }
        });
    }
}
