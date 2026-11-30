<?php

namespace App\Policies;

use App\Models\Customer;
use App\Models\User;
use App\Policies\Concerns\ChecksRoles;

class CustomerPolicy
{
    use ChecksRoles;

    /** US-0305 AC1 (D-26: Owner / Manager set the limit). */
    public function setCreditLimit(User $user): bool
    {
        return $this->isOwnerOrManager($user);
    }

    public function delete(User $user, Customer $customer): bool
    {
        return $this->isOwnerOrManager($user) && $this->sameStore($user, $customer);
    }

    /**
     * The public statement link: any role may send it, only Owner / Manager renew or stop it
     * (a renewed or stopped link no longer opens for the customer).
     */
    public function manageStatementLink(User $user, Customer $customer): bool
    {
        return $this->isOwnerOrManager($user) && $this->sameStore($user, $customer);
    }

    /** US-0301 AC4: deactivate / reactivate (Owner / Manager). */
    public function changeStatus(User $user, Customer $customer): bool
    {
        return $this->isOwnerOrManager($user) && $this->sameStore($user, $customer);
    }
}
