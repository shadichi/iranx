package com.iranexchange.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import androidx.annotation.RequiresApi
import io.flutter.app.FlutterApplication

class MainApplication : FlutterApplication() {

    override fun onCreate() {
        super.onCreate()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            createNotificationChannel()
        }
    }


    @RequiresApi(Build.VERSION_CODES.O)
    private fun createNotificationChannel() {
        val notificationManager = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        val channelId = "irx_notification"

        val channel =
            NotificationChannel(channelId, "iran_exchange_channel", NotificationManager.IMPORTANCE_HIGH)
        channel.description = "iran_exchange notifications"
        notificationManager.createNotificationChannel(channel)
    }
}
