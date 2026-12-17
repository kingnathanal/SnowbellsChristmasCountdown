set -euo pipefail
mkdir -p screens
python3 - <<'PY'
from pathlib import Path
p=Path('iOS/Snowbells.swift')
s=p.read_text().replace('switch event {','''if event.hasPrefix("shot") {
                let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                try? event.write(to: dir.appendingPathComponent("shot"), atomically:true, encoding:.utf8)
                if let web = message.webView {
                    func waitForCapture() {
                        if FileManager.default.fileExists(atPath: dir.appendingPathComponent(event+"-done").path) {
                            web.evaluateJavaScript("window.advanceScene()", completionHandler:nil)
                        } else {
                            DispatchQueue.main.asyncAfter(deadline:.now()+0.25){ waitForCapture() }
                        }
                    }
                    waitForCapture()
                }
                return
            }
            switch event {''')
p.write_text(s)
p=Path('index.html')
p.write_text(p.read_text().replace('</script></html>', '</script><script>'+Path('scenes.js').read_text()+'</script></html>'))
PY
xcrun simctl list devices available
xcodebuild -quiet -project iOS/Snowbells.xcodeproj -scheme Snowbells -destination 'generic/platform=iOS Simulator' -derivedDataPath build CODE_SIGNING_ALLOWED=NO build
for model in "$DEVICE"; do
 if [ "$model" = iPhone ]; then match='iPhone (17|16|15|14) Pro Max'; else match='iPad Pro 13-inch|iPad Air 13-inch|iPad Pro .*12.9'; fi
 id=$(xcrun simctl list devices available | grep -E "$match" | grep -Eo '[A-F0-9-]{36}' | head -1)
 echo "$id"
 xcrun simctl boot "$id"
 xcrun simctl bootstatus "$id" -b
 xcrun simctl status_bar "$id" override --time '9:41' --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularMode active --cellularBars 4 || true
 xcrun simctl install "$id" build/Build/Products/Debug-iphonesimulator/Snowbells.app
 app=dev.williambritton.snowbells
 dir=$(xcrun simctl get_app_container "$id" "$app" data)
 xcrun simctl launch "$id" "$app"
 n=0
 for i in {1..800}; do
   signal=$(cat "$dir/Documents/shot" 2>/dev/null || true)
   if [[ "$signal" == shotError* ]]; then echo "$signal"; break; fi
   if [ "$signal" = "shot$((n+1))" ]; then
     n=$((n+1))
     sleep .55
     xcrun simctl io "$id" screenshot --type=png "screens/$model-0$n.png"
     touch "$dir/Documents/shot$n-done"
     if [ "$n" = 5 ]; then break; fi
   fi
   sleep .2
 done
 if [ "$n" = 0 ]; then xcrun simctl io "$id" screenshot "screens/$model-check.png"; fi
 xcrun simctl shutdown "$id"
 test "$n" = 5
done
sips -g pixelHeight -g pixelWidth screens/*.png
