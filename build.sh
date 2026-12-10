set -e
bash site.sh
npm install
npx cap add android
unzip -o androidres.zip -d android/app/src/main/
sed -i 's#</manifest>#<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/><uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/><uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/><uses-permission android:name="android.permission.FOREGROUND_SERVICE"/><uses-permission android:name="android.permission.FOREGROUND_SERVICE_LOCATION"/></manifest>#' android/app/src/main/AndroidManifest.xml
sed -i "s/versionCode 1$/versionCode ${GITHUB_RUN_NUMBER:-1}/" android/app/build.gradle
npx cap sync android
cd android
chmod +x gradlew
./gradlew assembleDebug
cd ..
cp android/app/build/outputs/apk/debug/app-debug.apk ahdak.apk
if [ -n "$KEYSTORE_B64" ] && [ -n "$KEYSTORE_PASS" ]; then
  echo "$KEYSTORE_B64" | base64 -d > "$RUNNER_TEMP/ks.p12"
  BT=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -n 1)
  "$BT/apksigner" sign --ks "$RUNNER_TEMP/ks.p12" --ks-type PKCS12 --ks-pass env:KEYSTORE_PASS ahdak.apk
  "$BT/apksigner" verify ahdak.apk
  rm "$RUNNER_TEMP/ks.p12"
  echo "SIGNED with the permanent key"
else
  echo "No permanent key set: signed with a temporary debug key"
fi
