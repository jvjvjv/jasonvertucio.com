<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Schedule;
use Jvjvjv\CodeTalker\Jobs\BackfillConversationUsageJob;

/*
|--------------------------------------------------------------------------
| Console Routes
|--------------------------------------------------------------------------
|
| This file is where you may define all of your Closure based console
| commands. Each Closure is bound to a command instance allowing a
| simple approach to interacting with each command's IO methods.
|
*/

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->describe('Display an inspiring quote');

Schedule::command('ai:sync-conversation-usage')
    ->twiceDaily(0, 12)
    ->withoutOverlapping();

Schedule::job(new BackfillConversationUsageJob(false, 500))
    ->weekly()
    ->sundays()
    ->at('05:45')
    ->name('ai:daily-conversation-usage-backfill')
    ->withoutOverlapping();

Schedule::command('resume:sweep-expired-documents')
    ->hourly()
    ->withoutOverlapping();

Schedule::command('voice:sweep-cache')
    ->daily()
    ->withoutOverlapping();

Schedule::command('mcp:sweep-call-log')
    ->daily()
    ->withoutOverlapping();

Schedule::command('applications:mark-ghosted')
    ->dailyAt('03:00')
    ->withoutOverlapping();

Schedule::command('applications:draft-follow-ups')
    ->dailyAt('09:00')
    ->withoutOverlapping();
