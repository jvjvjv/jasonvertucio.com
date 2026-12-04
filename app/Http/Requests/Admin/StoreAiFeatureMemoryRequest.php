<?php

namespace App\Http\Requests\Admin;

use Illuminate\Foundation\Http\FormRequest;
use Jvjvjv\CodeTalker\Services\Management\AiMemoryManager;

class StoreAiFeatureMemoryRequest extends FormRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return AiMemoryManager::createRules();
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'user_id.required_without' => 'Choose a user.',
            'visitor_email.required_without' => 'Enter a visitor email address.',
        ];
    }
}
