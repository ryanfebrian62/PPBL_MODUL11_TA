<?php

use App\Http\Controllers\Api\CatatanController;
use Illuminate\Support\Facades\Route;

/*
| Endpoint RESTful API DailyNote (prefix /api otomatis):
| GET    /api/catatan        -> index
| GET    /api/catatan/{id}   -> show
| POST   /api/catatan        -> store
| PUT    /api/catatan/{id}   -> update
| DELETE /api/catatan/{id}   -> destroy
*/
Route::apiResource('catatan', CatatanController::class)
    ->parameters(['catatan' => 'id']);
