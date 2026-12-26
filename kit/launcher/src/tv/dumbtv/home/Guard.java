package tv.dumbtv.home;

import android.accessibilityservice.AccessibilityService;
import android.app.ActivityOptions;
import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.ActivityNotFoundException;
import android.content.ComponentName;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.PixelFormat;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.view.View;
import android.view.WindowManager;
import android.view.accessibility.AccessibilityEvent;

/**
 * Fire OS keeps HOME bound to Amazon's protected launcher and handles the HOME key before any
 * accessibility filter sees it, so this service waits for Amazon's home window and replaces it.
 *
 * A plain startActivity right after a HOME press is held back by Android's five-second
 * app-switch delay. An alarm-fired PendingIntent is sent by system_server, which is exempt,
 * so {@link #home} launches through an alarm. That alarm only fires at once when the global
 * {@code alarm_manager_constants} has {@code min_futurity=0}; install.sh sets it.
 *
 * Amazon's home is covered with a plain overlay until ours has drawn, so it never shows.
 *
 * One launch is not always enough: it can be dropped or arrive late. So a swap stays pending
 * until our Home has actually resumed, and is retried a few times while it has not. Only another
 * app's activity coming to the front calls a swap off; a dialog, toast or screensaver window from
 * some other package does not. After a power-on the service may connect when Amazon's home is
 * already showing, with no event to react to, so it swaps once by itself ({@code boot=leave} in
 * home.conf turns that off).
 */
public final class Guard extends AccessibilityService {
    static final String AMAZON = "com.amazon.tv.launcher";
    private static final String AMAZON_HOME = "com.amazon.tv.launcher.ui.HomeActivity_vNext";
    private static final long COVER_MAX_MS = 1500;
    /** Waits between launch attempts while our Home has still not come up. */
    private static final long[] RETRY_MS = {400, 800, 1600};
    /** How long after power-on a newly connected service still counts as "just booted". */
    private static final long BOOT_MS = 180_000;
    private static final long BOOT_DELAY_MS = 1500;

    private static volatile boolean paused;
    /** Our Home activity is resumed. Written and read on the main thread. */
    private static boolean homeFront;
    private static Guard running;

    private final Handler handler = new Handler(Looper.getMainLooper());
    private final Runnable uncover = this::uncover;
    private final Runnable attempt = this::attempt;
    private final Runnable boot = this::boot;
    private View cover;
    /** A swap was started and our Home has not resumed since. */
    private boolean pending;
    private int tries;

    /** Lets Amazon's home stay on screen until the user leaves it. */
    static void pause() {
        paused = true;
    }

    static void home(Context c) {
        AlarmManager alarms = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        alarms.setExact(AlarmManager.ELAPSED_REALTIME, SystemClock.elapsedRealtime(), launch(c));
    }

    /** Our Home is on screen: the swap, if one was pending, is done. */
    static void arrived(Context c) {
        homeFront = true;
        cancel(c);
        if (running != null) running.settle();
    }

    /** Our Home left the screen. */
    static void left() {
        homeFront = false;
    }

    /** Drops a queued launch, so it cannot pull the user back after they opened an app. */
    private static void cancel(Context c) {
        AlarmManager alarms = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
        alarms.cancel(launch(c));
    }

    /** Called once our home window is on screen. */
    static void shown() {
        if (running != null) running.uncover();
    }

    private static PendingIntent launch(Context c) {
        Intent i = new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
                .setClass(c, Home.class)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED);
        return PendingIntent.getActivity(c, 0, i, PendingIntent.FLAG_UPDATE_CURRENT,
                ActivityOptions.makeCustomAnimation(c, 0, 0).toBundle());
    }

    static void amazon(Context c) {
        pause();
        Intent i = new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
                .setPackage(AMAZON).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        try {
            c.startActivity(i);
        } catch (ActivityNotFoundException e) {
            paused = false;
        }
    }

    @Override
    protected void onServiceConnected() {
        running = this;
        View view = new View(this);
        view.setVisibility(View.GONE);
        WindowManager.LayoutParams lp = new WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT, WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE
                        | WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE
                        | WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                PixelFormat.OPAQUE);
        lp.windowAnimations = 0;
        ((WindowManager) getSystemService(WINDOW_SERVICE)).addView(view, lp);
        cover = view;
        if (SystemClock.elapsedRealtime() < BOOT_MS) handler.postDelayed(boot, BOOT_DELAY_MS);
    }

    /** Amazon's home may have appeared before this service was connected: no event will come. */
    private void boot() {
        if (paused || pending || homeFront) return;
        if ("leave".equals(Config.get(this).get("boot", "home"))) return;
        swap();
    }

    @Override
    public void onDestroy() {
        handler.removeCallbacks(uncover);
        handler.removeCallbacks(attempt);
        handler.removeCallbacks(boot);
        if (cover != null) ((WindowManager) getSystemService(WINDOW_SERVICE)).removeView(cover);
        if (running == this) running = null;
        super.onDestroy();
    }

    @Override
    public void onAccessibilityEvent(AccessibilityEvent e) {
        if (e.getEventType() != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return;
        CharSequence pkg = e.getPackageName(), cls = e.getClassName();
        if (pkg == null) return;
        if (!AMAZON.contentEquals(pkg)) {
            if ("com.android.systemui".contentEquals(pkg) || "android".contentEquals(pkg)) return;
            paused = false;
            if (getPackageName().contentEquals(pkg) || !isActivity(pkg, cls)) return;
            // The user opened an app: stop trying to bring our Home up.
            cancel(this);
            settle();
            uncover();
            return;
        }
        if (paused || cls == null || !AMAZON_HOME.contentEquals(cls)) return;
        // While a swap is pending its retries cover this; while our Home is resumed the event
        // is a late one from before the swap.
        if (pending || homeFront) return;
        swap();
    }

    private boolean isActivity(CharSequence pkg, CharSequence cls) {
        if (cls == null) return false;
        try {
            getPackageManager().getActivityInfo(
                    new ComponentName(pkg.toString(), cls.toString()), 0);
            return true;
        } catch (PackageManager.NameNotFoundException | RuntimeException e) {
            return false;
        }
    }

    private void swap() {
        pending = true;
        tries = 0;
        handler.removeCallbacks(attempt);
        attempt();
    }

    /** Launches our Home, and again after a wait for as long as it has not resumed. */
    private void attempt() {
        if (!pending) return;
        if (paused) {
            pending = false;
            return;
        }
        cover();
        home(this);
        if (tries < RETRY_MS.length) handler.postDelayed(attempt, RETRY_MS[tries++]);
        else pending = false;
    }

    private void settle() {
        pending = false;
        handler.removeCallbacks(attempt);
        handler.removeCallbacks(boot);
    }

    /** The overlay window exists from service start; a GONE root keeps its surface hidden. */
    private void cover() {
        if (cover == null) return;
        cover.setBackgroundColor(Config.get(this).background());
        cover.setVisibility(View.VISIBLE);
        handler.removeCallbacks(uncover);
        handler.postDelayed(uncover, COVER_MAX_MS);
    }

    private void uncover() {
        handler.removeCallbacks(uncover);
        if (cover != null) cover.setVisibility(View.GONE);
    }

    @Override
    public void onInterrupt() {}
}
