<?php

namespace App\Services\Assistant;

use RuntimeException;

/** A tool call the store's data or the user's role does not allow; the model reads the message. */
class AssistantRefusal extends RuntimeException {}
