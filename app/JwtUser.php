<?php

namespace App;

use Illuminate\Contracts\Auth\Authenticatable as AuthenticatableContract;

/**
 * Lightweight authenticated principal built from a verified JWT.
 *
 * It deliberately does not extend Eloquent: the users in this application's
 * local database are unrelated to the users of the auth service that issues
 * the tokens.
 */
class JwtUser implements AuthenticatableContract
{
    protected $id;
    protected $name;
    protected $email;

    public function __construct($id, $name = null, $email = null)
    {
        $this->id = $id;
        $this->name = $name;
        $this->email = $email;
    }

    public function getAuthIdentifierName()
    {
        return 'id';
    }

    public function getAuthIdentifier()
    {
        return $this->id;
    }

    public function getAuthPassword()
    {
        return '';
    }

    public function getRememberToken()
    {
        return null;
    }

    public function setRememberToken($value)
    {
        // Tokens are stateless; there is nothing to persist.
    }

    public function getRememberTokenName()
    {
        return null;
    }

    public function getId()
    {
        return $this->id;
    }

    public function getName()
    {
        return $this->name;
    }

    public function getEmail()
    {
        return $this->email;
    }
}
