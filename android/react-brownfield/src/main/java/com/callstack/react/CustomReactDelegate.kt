package com.callstack.react

import android.app.Activity
import android.os.Bundle
import com.facebook.react.ReactDelegate
import com.facebook.react.ReactHost

class CustomReactDelegate(
    activity: Activity?,
    reactHost: ReactHost,
    appKey: String,
    launchOptions: Bundle?
): ReactDelegate(
    activity,
    reactHost,
    appKey,
    launchOptions
)
