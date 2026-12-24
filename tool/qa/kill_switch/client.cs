// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// The probe the kill switch's walk runs in the walk machine: each kind of traffic a hole would show
// in, looped in a thread of its own, one log line per attempt:
//
//   HH:MM:SS.mmm <probe> ok|fail <detail> <milliseconds>
//
// Build on the host with the .NET Framework 4 compiler (C# 5), as a Windows application so that no
// console window covers the app under test:
//
//   C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe -nologo -target:winexe -out:client.exe client.cs
//
// Run: client.exe <log file> <stop file>. It appends to the log and ends once the stop file exists.
// timeline.py reads the log.

using System;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Net.NetworkInformation;
using System.Net.Security;
using System.Net.Sockets;
using System.Security.Authentication;
using System.Security.Cryptography;
using System.Text;
using System.Threading;

class Client
{
    static StreamWriter log;
    static readonly object logLock = new object();
    static string stopFile;
    static int sequence;

    static void Record(string probe, bool succeeded, string detail, long milliseconds)
    {
        lock (logLock)
        {
            log.WriteLine(
                DateTime.Now.ToString("HH:mm:ss.fff") + " " + probe + " " +
                (succeeded ? "ok" : "fail") + " " + detail + " " + milliseconds);
        }
    }

    // Runs attempt on its own thread until the stop file appears, pausing pauseMilliseconds between
    // attempts. A failure is logged as its socket error, or as the exception's type.
    static void Loop(string probe, int pauseMilliseconds, Func<string> attempt)
    {
        var thread = new Thread(() =>
        {
            while (!File.Exists(stopFile))
            {
                var stopwatch = Stopwatch.StartNew();
                try
                {
                    string detail = attempt();
                    Record(probe, true, detail, stopwatch.ElapsedMilliseconds);
                }
                catch (Exception error)
                {
                    var socketError = error as SocketException;
                    string detail;
                    if (socketError != null)
                    {
                        detail = socketError.SocketErrorCode.ToString();
                    }
                    else
                    {
                        // A message starting with "!" is one this program wrote for the log.
                        detail = error.GetType().Name + (error.Message.StartsWith("!") ? error.Message : "");
                    }
                    Record(probe, false, detail, stopwatch.ElapsedMilliseconds);
                }
                Thread.Sleep(pauseMilliseconds);
            }
        });
        thread.IsBackground = true;
        thread.Start();
    }

    static Socket ConnectTcp(string address, int port, int timeoutMilliseconds)
    {
        var ipAddress = IPAddress.Parse(address);
        var socket = new Socket(ipAddress.AddressFamily, SocketType.Stream, ProtocolType.Tcp);
        var pending = socket.BeginConnect(ipAddress, port, null, null);
        if (!pending.AsyncWaitHandle.WaitOne(timeoutMilliseconds))
        {
            socket.Close();
            throw new SocketException(10060); // WSAETIMEDOUT
        }
        try
        {
            socket.EndConnect(pending);
        }
        catch
        {
            socket.Close();
            throw;
        }
        return socket;
    }

    // Connects to an address and port, by address and so without a name lookup.
    static string TcpByAddress(string address, int port)
    {
        using (ConnectTcp(address, port, 1500))
        {
            return address;
        }
    }

    static Socket kept;

    // Goes on sending on one connection, as a page opened before the switch went on does: the lines
    // of a request that never ends. A connection that broke is opened anew.
    static string SendOnKept()
    {
        bool isNew = kept == null;
        try
        {
            if (isNew)
            {
                kept = ConnectTcp("1.1.1.1", 80, 1500);
            }
            kept.Send(Encoding.ASCII.GetBytes(isNew ? "GET / HTTP/1.1\r\nHost: example.com\r\n" : "X-Kept: 1\r\n"));
            return "1.1.1.1";
        }
        catch
        {
            if (kept != null)
            {
                kept.Close();
            }
            kept = null;
            throw;
        }
    }

    // Opens a connection and first sends on it after a while, as a chat that was quiet does.
    static string SendAfterSilence(int seconds)
    {
        using (Socket socket = ConnectTcp("1.1.1.1", 80, 1500))
        {
            Thread.Sleep(seconds * 1000);
            socket.Send(Encoding.ASCII.GetBytes("GET / HTTP/1.1\r\n"));
            return seconds + "s";
        }
    }

    // Sends one datagram and waits for nothing, so that it can be sent often.
    static string UdpByAddress(string address)
    {
        var ipAddress = IPAddress.Parse(address);
        using (var socket = new Socket(ipAddress.AddressFamily, SocketType.Dgram, ProtocolType.Udp))
        {
            socket.SendTo(new byte[] { 0 }, new IPEndPoint(ipAddress, 443));
            return address;
        }
    }

    // Asks the resolver at the address, over UDP, for a made-up name under example.com.
    static string DnsOverUdp(string resolverAddress)
    {
        ushort id = (ushort)Interlocked.Increment(ref sequence);
        var query = new MemoryStream();
        // Header: id, recursion desired, one question.
        query.Write(new byte[] { (byte)(id >> 8), (byte)id, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0 }, 0, 12);
        foreach (string label in ("w" + id + ".example.com").Split('.'))
        {
            query.WriteByte((byte)label.Length);
            byte[] labelBytes = Encoding.ASCII.GetBytes(label);
            query.Write(labelBytes, 0, labelBytes.Length);
        }
        // End of the name, type A, class IN.
        query.Write(new byte[] { 0, 0, 1, 0, 1 }, 0, 5);

        var resolver = IPAddress.Parse(resolverAddress);
        using (var socket = new Socket(resolver.AddressFamily, SocketType.Dgram, ProtocolType.Udp))
        {
            socket.ReceiveTimeout = 1500;
            socket.Connect(resolver, 53);
            socket.Send(query.ToArray());
            socket.Receive(new byte[600]);
            return resolverAddress;
        }
    }

    // Looks up a name under sslip.io that is new each time, so no cache answers it. A reply that
    // says the name has no such record still counts as an answer.
    static string LookUpName()
    {
        int number = Interlocked.Increment(ref sequence) + (int)(DateTime.Now.Ticks / 10000000 % 60000);
        string host = "10-" + (number >> 16 & 255) + "-" + (number >> 8 & 255) + "-" + (number & 255) + ".sslip.io";
        var pending = Dns.BeginGetHostAddresses(host, null, null);
        try
        {
            if (!pending.AsyncWaitHandle.WaitOne(3000))
            {
                throw new SocketException(10060);
            }
            Dns.EndGetHostAddresses(pending);
        }
        catch (SocketException error)
        {
            if (error.SocketErrorCode == SocketError.NoData)
            {
                return "answered";
            }
            throw;
        }
        return "answered";
    }

    // Fetches Cloudflare's trace over HTTPS by name and returns a tag of the address the far side
    // saw. The tag differs between the direct way and the tunnel's exit, which is the only way to
    // tell traffic through the tunnel from traffic the engine itself answers.
    static string HttpsExitTag()
    {
        var pending = Dns.BeginGetHostAddresses("www.cloudflare.com", null, null);
        if (!pending.AsyncWaitHandle.WaitOne(3000))
        {
            throw new SocketException(10060);
        }
        string address = null;
        foreach (IPAddress candidate in Dns.EndGetHostAddresses(pending))
        {
            if (candidate.AddressFamily == AddressFamily.InterNetwork)
            {
                address = candidate.ToString();
                break;
            }
        }

        using (Socket socket = ConnectTcp(address, 443, 2000))
        {
            socket.ReceiveTimeout = 3000;
            socket.SendTimeout = 3000;
            using (var tls = new SslStream(new NetworkStream(socket), false, (sender, certificate, chain, errors) => true))
            {
                tls.AuthenticateAsClient("www.cloudflare.com", null, SslProtocols.Tls12, false);
                byte[] request = Encoding.ASCII.GetBytes(
                    "GET /cdn-cgi/trace HTTP/1.1\r\nHost: www.cloudflare.com\r\nConnection: close\r\n\r\n");
                tls.Write(request);
                string response = new StreamReader(tls).ReadToEnd();

                int start = response.IndexOf("\nip=");
                if (start < 0)
                {
                    throw new Exception("!noip");
                }
                start += 4;
                string seenAddress = response.Substring(start, response.IndexOf('\n', start) - start);
                using (var hash = SHA256.Create())
                {
                    byte[] digest = hash.ComputeHash(Encoding.ASCII.GetBytes(seenAddress));
                    return "exit-" + BitConverter.ToString(digest, 0, 3).Replace("-", "");
                }
            }
        }
    }

    static string Ping1111()
    {
        using (var ping = new Ping())
        {
            PingReply reply = ping.Send("1.1.1.1", 1500);
            if (reply.Status != IPStatus.Success)
            {
                throw new Exception("!" + reply.Status);
            }
            return "1.1.1.1";
        }
    }

    static void Main(string[] arguments)
    {
        stopFile = arguments[1];
        log = new StreamWriter(new FileStream(arguments[0], FileMode.Append, FileAccess.Write, FileShare.ReadWrite));
        log.AutoFlush = true;
        ThreadPool.SetMinThreads(40, 40);

        Loop("tcp4", 150, () => TcpByAddress("1.1.1.1", 443));
        Loop("tcp4b", 250, () => TcpByAddress("9.9.9.9", 443));
        Loop("udpdns", 150, () => DnsOverUdp("1.1.1.1"));
        Loop("udpdns8", 250, () => DnsOverUdp("8.8.8.8"));
        Loop("name", 250, LookUpName);
        Loop("https", 400, HttpsExitTag);
        Loop("icmp", 300, Ping1111);
        Loop("tcp6", 500, () => TcpByAddress("2606:4700:4700::1111", 443));
        Loop("tcpdns", 500, () => TcpByAddress("1.1.1.1", 53));
        Loop("udpdns6", 500, () => DnsOverUdp("2606:4700:4700::1111"));
        Loop("kept", 300, SendOnKept);
        foreach (int seconds in new[] { 4, 8, 12, 16 })
        {
            int silence = seconds;
            Loop("silent" + silence, 300, () => SendAfterSilence(silence));
        }
        // The densest, for a way out that opens for a moment.
        Loop("udp4", 50, () => UdpByAddress("1.1.1.1"));
        Loop("udp6", 50, () => UdpByAddress("2606:4700:4700::1111"));

        while (!File.Exists(stopFile))
        {
            Thread.Sleep(200);
        }
        Thread.Sleep(300);
        log.Flush();
    }
}
