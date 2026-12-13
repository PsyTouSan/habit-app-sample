package com.example.ayumion;

import android.util.Log;

import androidx.test.platform.app.InstrumentationRegistry;
import androidx.test.uiautomator.UiDevice;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.ServerSocket;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

/**
 * アプリプロセスは su を起動すると戻ってこない。
 * 計測プロセスのシェルでコマンドを実行し、結果だけ返す。
 */
public final class EmulatorShellServer {
    private static final String TAG = "EmulatorShellServer";
    static final int PORT = 8099;
    private static boolean started;

    private EmulatorShellServer() {}

    public static synchronized void start() {
        if (started) {
            return;
        }
        final ServerSocket server;
        try {
            final ServerSocket opened = new ServerSocket();
            try {
                opened.setReuseAddress(true);
                opened.bind(
                        new InetSocketAddress(InetAddress.getByName("127.0.0.1"), PORT));
            } catch (IOException error) {
                opened.close();
                throw error;
            }
            server = opened;
        } catch (IOException error) {
            Log.e(TAG, "bind failed", error);
            return;
        }
        started = true;
        Thread thread = new Thread(() -> serve(server), "emulator-shell");
        thread.setDaemon(true);
        thread.start();
    }

    private static void serve(ServerSocket server) {
        Log.i(TAG, "listening on " + PORT);
        while (true) {
            try (Socket socket = server.accept()) {
                socket.setSoTimeout(10000);
                handle(socket);
            } catch (Exception error) {
                Log.w(TAG, "client failed", error);
            }
        }
    }

    private static void handle(Socket socket) throws IOException {
        BufferedReader reader =
                new BufferedReader(
                        new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8));
        String command = reader.readLine();
        byte[] response = run(command).getBytes(StandardCharsets.UTF_8);
        OutputStream out = socket.getOutputStream();
        out.write(response);
        out.flush();
    }

    private static String run(String command) {
        if (command == null || command.trim().isEmpty()) {
            return "1\nempty command\n";
        }
        try {
            UiDevice device = UiDevice.getInstance(InstrumentationRegistry.getInstrumentation());
            // 計測側はシェルを通さずトークン分割して実行する。; や echo は使わない。
            String output = device.executeShellCommand(command);
            Log.i(TAG, command + " -> " + output);
            if (output == null || failed(output)) {
                return "1\n" + output;
            }
            return "0\n" + output;
        } catch (Exception error) {
            Log.e(TAG, command, error);
            return "1\n" + error + "\n";
        }
    }

    private static boolean failed(String output) {
        String lowered = output.toLowerCase();
        return lowered.contains("not found")
                || lowered.contains("permission denied")
                || lowered.contains("inaccessible")
                || lowered.contains("exception")
                || lowered.contains("unknown command");
    }
}
