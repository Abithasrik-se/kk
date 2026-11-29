# Install on your Android phone (no PC setup needed)
1. Create a free GitHub account, make a new **private** repository, and upload the contents of this zip
   (the `.github` folder must be included; "Add file > Upload files" works, or use git).
2. Open the repo's **Actions** tab > "Build Android APK" > **Run workflow**. Wait ~5-8 minutes.
3. Open the finished run, download the **kudukudupukaaran-apk** artifact (a zip containing `app-release.apk`).
4. Copy the APK to your phone, tap it, and allow "Install unknown apps" for your file manager/browser when asked.
5. Open the app, finish setup, allow notifications, set battery to Unrestricted, then use Settings > Send a preview.
If the build fails, open the failed step's log and send it to me; first builds usually need one or two small fixes.
