package com.callstack.react

import android.content.Context
import android.os.Bundle
import android.widget.FrameLayout
import androidx.fragment.app.FragmentActivity
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import com.facebook.react.ReactInstanceManager
import com.facebook.react.ReactRootView

object RNViewFactory {
    fun createFrameLayout(
        context: Context,
        activity: FragmentActivity,
        params: Bundle? = null,
    ): FrameLayout {
        val reactHost = RNBridgeManager.shared.getReactHost()
        val instanceManager: ReactInstanceManager? = RNBridgeManager.shared.getReactNativeHost()?.reactInstanceManager
        if (BuildConfig.IS_NEW_ARCHITECTURE_ENABLED) {
            val reactDelegate = reactHost?.let { CustomReactDelegate(activity, it, "BrownfieldRef", params) }!!
            
            val lifecycleObserver = object : DefaultLifecycleObserver {
                override fun onResume(owner: LifecycleOwner) {
                    reactDelegate.onHostResume()
                }

                override fun onPause(owner: LifecycleOwner) {
                    reactDelegate.onHostPause()
                }

                override fun onDestroy(owner: LifecycleOwner) {
                    reactDelegate.onHostDestroy()
                    owner.lifecycle.removeObserver(this) // Cleanup to avoid leaks
                }
            }

            activity.lifecycle.addObserver(lifecycleObserver)
            reactDelegate.loadApp()
            return reactDelegate.reactRootView as FrameLayout
        }

        val reactView = ReactRootView(context)
        reactView.startReactApplication(
            instanceManager,
            "BrownfieldRef",
            params,
        )
        return reactView
    }
}
