package tv.dumbtv.home;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.Path;
import android.view.View;

/** A faint thin chevron in the row margin, hinting that more tiles sit off-screen. */
final class Chevron extends View {
    private final boolean right;
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path path = new Path();

    Chevron(Context c, boolean right) {
        super(c);
        this.right = right;
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeWidth(Ui.dp(c, 2.5f));
        paint.setStrokeCap(Paint.Cap.ROUND);
        paint.setStrokeJoin(Paint.Join.ROUND);
        paint.setColor(0x59FFFFFF);
        setFocusable(false);
    }

    @Override
    protected void onDraw(Canvas canvas) {
        float cx = getWidth() / 2f, cy = getHeight() / 2f;
        float dx = Ui.dp(getContext(), 5), dy = Ui.dp(getContext(), 11);
        float tip = right ? dx : -dx;
        path.reset();
        path.moveTo(cx - tip, cy - dy);
        path.lineTo(cx + tip, cy);
        path.lineTo(cx - tip, cy + dy);
        canvas.drawPath(path, paint);
    }
}
