#!/usr/bin/env bash
set +e

export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
export ANDROID_AVD_HOME="${ANDROID_AVD_HOME:-$HOME/.android/avd}"

main() {
  echo "== SDK: $ANDROID_HOME"
  echo "which: $(command -v sdkmanager) $(command -v avdmanager) $(command -v emulator) $(command -v adb)"
  ls -l /dev/kvm || true
  adb devices

  echo "== Installing emulator + system image"
  yes | sdkmanager --sdk_root="$ANDROID_HOME" --install "emulator" "system-images;android-34;google_apis;x86_64" > sdkmanager.log 2>&1
  echo "sdkmanager exit: $?"
  tail -8 sdkmanager.log

  echo "== Creating AVD"
  mkdir -p "$ANDROID_AVD_HOME"
  echo "no" | avdmanager create avd -n test -k "system-images;android-34;google_apis;x86_64" -d pixel_5 --force
  echo "avdmanager exit: $?"
  ls -la "$ANDROID_AVD_HOME"

  echo "== Starting emulator"
  nohup "$ANDROID_HOME/emulator/emulator" -avd test -no-window -no-audio -no-boot-anim -gpu swiftshader_indirect -no-snapshot > emulator.log 2>&1 &
  EMU_PID=$!

  for i in $(seq 1 90); do
    if ! kill -0 "$EMU_PID" 2>/dev/null; then
      echo "emulator exited early"
      break
    fi
    boot=$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
    if [ "$boot" = "1" ]; then
      echo "booted after $((i * 10))s"
      break
    fi
    sleep 10
  done
  echo "boot=$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')"
  adb devices

  INSTALLED=""
  for f in $(find apk -name '*.apk'); do
    echo "== Trying $f"
    if adb install -r "$f"; then
      INSTALLED="$f"
      break
    fi
  done
  if [ -z "$INSTALLED" ]; then
    echo "no APK could be installed"
    return 1
  fi

  echo "== Launching app ($INSTALLED)"
  adb shell am start -W -n com.example.slinthello/android.app.NativeActivity
  sleep 8
  echo "pid=$(adb shell pidof com.example.slinthello)"
  adb shell input tap 540 1296
  sleep 2
  adb exec-out screencap -p > screen.png
  echo "== Foreground activity"
  adb shell dumpsys activity activities | grep -E "mResumedActivity|topResumedActivity"
  echo "== Logcat"
  adb logcat -d -t 400 | grep -iE "slint|panic|FATAL|AndroidRuntime|NativeActivity" | tail -40

  if [ -z "$(adb shell pidof com.example.slinthello)" ]; then
    echo "app process is not running"
    return 1
  fi
  return 0
}

main > run.log 2>&1
status=$?
cat run.log
exit $status
