// SPDX-License-Identifier: Zlib
package scripts;

import haxe.Json;
import haxe.io.Path;
import sys.FileSystem;
import sys.Http;
import sys.io.File;

function saveJsonToDataFile(url: String, fileName: String): Void {

    Sys.println('Fetching data from $url...');
    
    var ok = false;
    var json = "";
    while (!ok) {
        json = Http.requestUrl(url);
        Sys.println('Downloaded data. (length: ${json.length})');
        try {
            Json.parse(json);
            ok = true;
        } catch (_e: Any) {
            Sys.println("Data downloaded, but seems to be corrupted. Retrying...");
            Sys.sleep(0.5);
        }
    }
    
    Sys.println('Saving data to $fileName...');
    final dir = Path.join([Sys.getCwd(), "data"]);
    FileSystem.createDirectory(dir);
    File.saveContent(Path.join([dir, fileName]), json);
}

function main(): Void {

    final repo = "https://raw.githubusercontent.com/spdx/license-list-data";
    final ref = "refs/tags/v3.29.0";
    
    Sys.println('=== FETCHING LICENSE DATA, VERSION $ref ===');
    saveJsonToDataFile('$repo/$ref/json/licenses.json', "licenses.json");
    saveJsonToDataFile('$repo/$ref/json/exceptions.json', "exceptions.json");
}
