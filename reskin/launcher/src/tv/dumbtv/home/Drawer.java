package tv.dumbtv.home;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** "Other Apps": every app hidden from the home row, as a full page of the same tiles. */
public final class Drawer extends Activity {
    private final Handler ui = new Handler(Looper.getMainLooper());
    private final ExecutorService io = Executors.newSingleThreadExecutor();
    private final List<Tile> tiles = new ArrayList<>();
    private Config cfg;
    private LinearLayout column;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        cfg = Config.get(this);
        int edge = Ui.dp(this, Home.EDGE);

        ScrollView scroll = new ScrollView(this);
        scroll.setFocusable(false);
        scroll.setVerticalScrollBarEnabled(false);
        scroll.setOverScrollMode(View.OVER_SCROLL_NEVER);
        scroll.setClipChildren(false);
        scroll.setBackgroundColor(cfg.background());
        column = new LinearLayout(this);
        column.setOrientation(LinearLayout.VERTICAL);
        column.setClipChildren(false);
        column.setClipToPadding(false);
        column.setPadding(0, Ui.dp(this, 40), 0, Ui.dp(this, 32));
        scroll.addView(column, new FrameLayout.LayoutParams(-1, -2));

        TextView title = Ui.text(this, 34, Ui.TEXT, Ui.LIGHT);
        title.setText("Other Apps");
        title.setPadding(edge, 0, edge, Ui.dp(this, 16));
        column.addView(title);
        setContentView(scroll);

        io.execute(() -> {
            List<Item> hidden = new ArrayList<>();
            for (Item it : Catalog.apps(this)) {
                if (!Catalog.shown(cfg, Catalog.APPS, it)) hidden.add(it);
            }
            ui.post(() -> {
                if (!isDestroyed()) show(hidden);
            });
            for (Item it : hidden) Catalog.art(getPackageManager(), it);
            ui.post(() -> {
                for (Tile t : tiles) t.invalidate();
            });
        });
    }

    @Override
    protected void onDestroy() {
        io.shutdownNow();
        super.onDestroy();
    }

    private void show(List<Item> hidden) {
        int[] size = Tile.size(this, cfg);
        int fit = Tile.perScreen(cfg), edge = Ui.dp(this, Home.EDGE);
        LinearLayout row = null;
        for (int i = 0; i < hidden.size(); i++) {
            if (i % fit == 0) {
                row = new LinearLayout(this);
                row.setClipChildren(false);
                row.setClipToPadding(false);
                row.setPadding(edge, Ui.dp(this, 12), edge, Ui.dp(this, 8));
                column.addView(row);
            }
            Item it = hidden.get(i);
            Tile t = new Tile(this, it, Catalog.APPS, Catalog.label(cfg, it), size[0], size[1],
                    cfg.get(Config.LABELS), cfg.accent());
            t.setLongClickable(false);
            t.setOnClickListener(v -> open(it));
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-2, -2);
            lp.rightMargin = Ui.dp(this, Home.GAP);
            row.addView(t, lp);
            tiles.add(t);
        }
        if (tiles.isEmpty()) {
            Toast.makeText(this, "No hidden apps", Toast.LENGTH_SHORT).show();
            finish();
        } else {
            tiles.get(0).requestFocus();
        }
    }

    private void open(Item it) {
        if (Guard.AMAZON.equals(it.id)) Guard.pause();
        try {
            startActivity(new Intent(it.intent).addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED));
        } catch (ActivityNotFoundException | SecurityException e) {
            Toast.makeText(this, "Could not open that", Toast.LENGTH_SHORT).show();
        }
    }
}
