package com.example.sera_z

import androidx.test.core.app.ActivityScenario
import androidx.test.espresso.Espresso.onView
import androidx.test.espresso.assertion.ViewAssertions.matches
import androidx.test.espresso.matcher.ViewMatchers.isDisplayed
import androidx.test.espresso.matcher.ViewMatchers.isRoot
import androidx.test.espresso.matcher.ViewMatchers.withClassName
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.hamcrest.Matchers.endsWith
import org.junit.Test
import org.junit.runner.RunWith

/**
 * Smoke test native Android.
 *
 * Espresso tidak membaca widget Flutter. Test ini hanya memastikan activity
 * dan FlutterView benar-benar tampil. Alur aplikasi diuji lewat integration_test.
 */
@RunWith(AndroidJUnit4::class)
class MainActivityTest {
    @Test
    fun aplikasiMembukaFlutterView() {
        ActivityScenario.launch(MainActivity::class.java).use {
            onView(isRoot()).check(matches(isDisplayed()))
            onView(withClassName(endsWith("FlutterView")))
                .check(matches(isDisplayed()))
        }
    }
}
