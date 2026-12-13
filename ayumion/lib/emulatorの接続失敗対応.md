emulatorの起動時に接続が出来ない場合は実行すると効果があるかも。

adb forward --remove-all
adb shell am force-stop com.example.ayumion
adb logcat -c
flutter run -d emulator-5554
