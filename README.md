# Lesson Ink

Lesson Ink is a local companion for typing handwritten-style notes during a OneNote lesson. It requires macOS 14 or later and Microsoft OneNote for Mac. Run `./build.sh` from this folder with the macOS command-line developer tools installed, then open `build/Lesson Ink.app`.

## During a lesson

1. Open the page in Microsoft OneNote for Mac. Click a blank spot on the page or place the cursor where the working should go.
2. Switch to Lesson Ink and type the working. Use the math-symbol row for common symbols, and choose the ink color and size in the preview.
3. Click **Send to OneNote** or press **⌘Return**. The first time, macOS may ask you to allow Lesson Ink under **System Settings → Privacy & Security → Accessibility** so it can switch to OneNote and press Paste. After allowing it, click the intended location in OneNote and send again.
4. **Copy Ink** works without Accessibility access. Return to OneNote, click the page and press **⌘V**. **Save PNG** exports the same transparent image.

The output is a movable, resizable picture in OneNote. Individual pen strokes cannot be edited there. Keep your typed draft open to revise and resend it. Type a new block when you want to use a different ink color. Speech is a disabled placeholder and uses no microphone permissions.

The app draws an original set of pen paths for common letters, digits and math symbols, with small changes in slant, baseline and stroke weight. Other characters use macOS fonts. Rendering and previews run locally. The example PDFs are used as visual references and are not bundled with the app.

## Rehearse in Zoom

In the Zoom desktop app, select **Share → Screens** and choose the **OneNote window**. Participants can then follow the notebook while you compose in Lesson Ink. Sharing the entire desktop also shows the Lesson Ink window when it comes to the foreground. [Zoom screen-sharing guide](https://support.zoom.com/hc/en/article?id=zm_kb&sysparm_article=KB0060596)

Before your first lesson, use a blank practice page in a test meeting. Keep OneNote open and unminimized. Type and send a short equation using **⌘Return**, then check the insertion point and the participant view. Try **Copy Ink** and **⌘V** as well. Confirm the pasted picture stays visible when you switch back to Lesson Ink. Set up Accessibility ahead of the call if you want one-click sending.

## Verify the renderer

```sh
"build/Lesson Ink.app/Contents/MacOS/Lesson Ink" --verify-renderer /tmp/lesson-ink-preview.png
```
