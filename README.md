# Waleed Lesson Ink

Lesson Ink is a local companion for typing handwritten-style notes during a OneNote lesson. It requires macOS 14 or later and Microsoft OneNote for Mac. Run `./build.sh` from this folder with the macOS command-line developer tools installed, then open `build/Waleed Lesson Ink.app`.

## During a lesson

1. Open the page in Microsoft OneNote for Mac. Click a blank spot on the page or place the cursor where the working should go.
2. Switch to Lesson Ink and type your working or paste a complete lesson from ChatGPT. The preview cleans up Markdown headings and bullets and converts common LaTeX such as `x^2`, `\theta`, and `\sqrt{4}` to readable notation. Use the math-symbol row or edit the source text to correct anything in the preview.
3. Click **Send to OneNote** or press **⌘Return**. The first time, macOS may ask you to allow Lesson Ink under **System Settings → Privacy & Security → Accessibility** so it can switch to OneNote and press Paste. After allowing it, click the intended location in OneNote and send again.
4. **Copy Ink** works without Accessibility access. Return to OneNote, click the page and press **⌘V**. **Save PNG** exports the same transparent image.

The output is a movable, resizable picture in OneNote. Individual pen strokes cannot be edited there. Keep your typed draft open to revise and resend it. For especially long lessons, the preview shows numbered parts. Send each part in order, choosing its insertion point on the same OneNote page. Speech is a disabled placeholder and uses no microphone permissions.

## Train your handwriting

Open **My Handwriting**. Select a letter, number, or symbol, then draw it and click **Save sample**. The solid line is the writing baseline. Save up to three natural versions of each character. If you want to use an existing note, copy a tightly cropped character to the clipboard and click **Paste trace image** as a guide while you draw. Click **Done** to save the profile and refresh the preview. Train lowercase letters and digits first for the biggest change in typical math notes.

The profile stores your actual drawn paths locally. Any character you haven't trained uses the built-in pen paths or a macOS fallback font. The reference PDFs stay outside the app.

## Convert a screenshot

Choose **Screenshot → Choose Image** or **Read Clipboard Image**. The text is recognized on the Mac and added to the editable lesson. Check symbols, fractions, and reading order before sending. This imports readable text, including labels, while diagram lines and spatial layout remain in the source image.

## Keep Lesson Ink in the Dock

Open `build/Waleed Lesson Ink.app` in Finder. While the app is running, Control-click its Dock icon and choose **Options → Keep in Dock**. Keep the app at that location so the Dock shortcut stays valid.

Look for the lilac icon with a smiling notebook and mint pencil. The build also saves a standalone wordmark at `build/Waleed Lesson Ink Logo.png`.

## Rehearse in Zoom

In the Zoom desktop app, select **Share → Screens** and choose the **OneNote window**. Participants can then follow the notebook while you compose in Lesson Ink. Sharing the entire desktop also shows the Lesson Ink window when it comes to the foreground. [Zoom screen-sharing guide](https://support.zoom.com/hc/en/article?id=zm_kb&sysparm_article=KB0060596)

Before your first lesson, use a blank practice page in a test meeting. Keep OneNote open and unminimized. Type and send a short equation using **⌘Return**, then check the insertion point and the participant view. Try **Copy Ink** and **⌘V** as well. Confirm the pasted picture stays visible when you switch back to Lesson Ink. Set up Accessibility ahead of the call if you want one-click sending.

## Verify the renderer

```sh
"build/Waleed Lesson Ink.app/Contents/MacOS/Lesson Ink" --verify-renderer /tmp/lesson-ink-preview.png
```
