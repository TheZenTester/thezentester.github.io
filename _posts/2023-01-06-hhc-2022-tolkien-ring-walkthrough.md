---
title: HHC 2022 - Tolkien Ring Walkthrough
date: 2023-01-06 22:01:12 -0800
last_modified_at: 2023-01-09 09:09:54 -0800
render_with_liquid: false
description: The walkthrough for the Tolkien Ring, the first of 5 rings in the 2022 Holiday Hack Challenge
image:
  path: /content/images/2023/01/kringlecon-1.png
author: thezentester
slug: hhc-2022-tolkien-ring-walkthrough
redirect_from:
- /hhc-2022-tolkien-ring-walkthrough/
categories: [CTFs]
tags: [Holiday Hack Challenge, HHC 2022, SANS]
---

## Navigation Shortcut {#navigation-shortcut}

Go to the Tolkien Ring, its down in KringleCon tunnel, just past the Hall of Talks.

> Note: The locations of the challenges aren't meant to be a secret (though the location of some of the treasure boxes are!). Once you are in the KringleCon tunnel, you continue to progress down to each specific room tied to a ring (i.e. Tolkien Ring, Elfen Ring, etc.)

> Note: As you visit a new location, your "Destinations" will populate in the status bar, and can be used as a shortcut to transport to location. From the task bar, click on the purple Marker Icon (1) from the task bar, which will load the Destinations shortcut.  From there you can click on any of the locations you've previously visited (2) to use Santa's Christmas magic to teleport to the location. A location will be denoted with hyphens (i.e. `-`) until you visit the location.<br/>

![](/content/images/2022/12/image-10.png)

<h2 id="11-wireshark-challenge">1.1 Wireshark Challenge</h2>

<ul><li>Download the <code>suspicious.pcap</code> file</li><li>Click on the Raspberry Pi next to Sparkle Redberry to launch the terminal.  The upper pane will be used to answer questions, while the lower pane can be used to run commands via tools such as <code>tshark</code></li><li>Don't forget to type <code>hint</code> in the upper pane if you need a nudge!</li></ul>

<h3 id="1-there-are-objects-in-the-pcap-files-that-can-be-exported-by-wireshark-andor-tshark-what-type-of-objects-can-be-exported-from-this-pcap">1. There are objects in the PCAP files that can be exported by Wireshark and/or Tshark. What type of objects can be exported from this PCAP?</h3>

#### Wireshark {#wireshark}

Open the pcap in Wireshark, navigate to the `Conversations`, by navigating to `Statistics` (1) --&gt; `Conversations` (2)

![](/content/images/2022/12/image-14.png)

Analyze the conversations, and specifically on the `TCP` tab, it specifies traffic going over HTTP (port 80) and HTTPS (Port 443)

![](/content/images/2022/12/image-11.png)

#### Answer {#answer}

`http`

<h3 id="2-what-is-the-file-name-of-the-largest-file-we-can-export">2. What is the file name of the largest file we can export?</h3>

#### Wireshark {#wireshark-1}

![](/content/images/2022/12/image-12.png)

<ol><li>Click on File</li><li>Navigate to <code>Export Objects</code></li><li>Select <code>HTTP...</code></li></ol>

Which will load the following 3 files:

![](/content/images/2022/12/image-15.png)

This also gives us the answer to the next question...

#### Tshark {#tshark}

Based on the hint/syntax from [this link](https://tshark.dev/export/export_regular/)

```bash
tshark -Q -r $pcap_file --export-objects $protocol,$dest_dir
```
{: data-commands="1" }

Can use the command (needs the `files` directory to exist):

```bash
tshark -Q -r suspicious.pcap --export-objects 'http','files'
```
{: data-commands="1" }

Note that two different `app.php` files are downloaded, but Linux automatically renames one to `app(1).php`.

![](/content/images/2022/12/image-16.png)

#### Answer {#answer-1}

`app.php`

<h3 id="3-what-is-the-packet-number-that-starts-appphp">3. What is the packet number that starts <code>app.php</code>?</h3>

See the Wireshark Section from Question 2

#### Answer {#answer-2}

Packet # 687

<h3 id="4-what-is-the-ip-of-the-apache-server">4. What is the IP of the Apache Server?</h3>

#### Wireshark {#wireshark-2}

Inspect packet 687 to see the Source and Destination IPs, as well as the Source/Destination Ports. It's safe to assume the Apache Server would be running on port 80, so therefore the correct IP is 192.185.57.242.

Additionally, you could follow the TCP Stream (right click on packet 687 --&gt; `Follow` --&gt; `TCP Stream`), and note that the HTTP Server responding to the requests (click the drop down of `Entire Conversation`, and click on each of the options). The server responses will be the usual `HTTP/1.1 200 OK` headers.

#### Answer {#answer-3}

192.185.57.242

<h3 id="5-what-file-is-saved-to-the-infected-host">5. What file is saved to the infected host?</h3>

Inspecting the second `app.php` file shows your answer:

```bash
┌──(kali㉿kali)-[~/…/holidayhack2022/tolkien/suspicious/files]
└─$ tail  app\(1\).php                                                                                                                                   1 ⚙
    
    // now that we have the byte array, construct the blob from it
    let blob1 = new Blob([byteArray], {type: 'application/octet-stream'});

    saveAs(blob1, 'Ref_Sept24-2020.zip');

})();

</script>
</body>                        
```
{: data-commands="2" }

The `saveAs` function saves the blob as `Ref_Sept24-2020.zip`

#### Answer {#answer-4}

`Ref_Sept24-2020.zip`

<h3 id="6-attackers-used-bad-tls-certificates-in-this-traffic-what-countries-were-they-registered-to-submit-the-names-of-the-countries-in-alphabetical-order-separated-by-a-commas-ex-norway-south-korea">6. Attackers used bad TLS certificates in this traffic. What countries were they registered to? Submit the names of the countries in alphabetical order separated by a commas (Ex: Norway, South Korea).</h3>

```bash
tshark -r suspicious.pcap -Y 'ssl.handshake.type == 11' -T fields -e x509sat.CountryName | sort | uniq | sed -z 's/,/\n/g' | sort | uniq | sed -z 's/\n/,/g'
IE,IL,SS,US
```
{: data-commands="1" }

The command looks for `ssl.handshake` types where the server responds with the certificate.  We are then trying to extract the `x509sat.CountryName` field from those responses.  The `sort`, `uniq`, are intended to remove duplicates, while `sed` separates responses that have multiple country codes per line onto a new line.  After which there is another `sort` and `uniq` to remove duplicates, and `sed` takes each of the country codes and puts them.

Looking those values up, using a site such as [ssl.com](https://www.ssl.com/country-codes/) you find the answer: `Ireland, Israel, South Sudan, United States`

#### Wireshark {#wireshark-3}

Walking the dog a bit more to explain how you might extract some of those values (outside of the useful sources listed below), you could open up the file in wireshark. From there:

<ol><li>Add a <code>ssl.handshake.type == 11</code> filter to only look at the server sending it's certificate</li><li>Select a packet, and drill down into it's certificate</li><li>Highlight/select the <code>countryName</code>,</li><li>Click on the value in the hex output</li><li>Which shows the <code>CountryName</code> value in the footer of wireshark.</li></ol>

You in theory could go each packet and collect these names, but that's very cumbersome, and not befitting of a Linux master like yourself, which is why the recommended path is the `tshark`/`sort`/`uniq`/`sed` combo listed above.

![](/content/images/2022/12/image-17.png)

#### Answer {#answer-5}

`Ireland, Israel, South Sudan, United States`

#### Useful sources: {#useful-sources}

To find the `ssl.handshake.type == 11` value: [https://subscription.packtpub.com/book/networking-and-servers/9781785887819/4/ch04lvl1sec27/the-ssl-tls-handshake](https://subscription.packtpub.com/book/networking-and-servers/9781785887819/4/ch04lvl1sec27/the-ssl-tls-handshake)<br/>To find the `x509sat.CountryName` code to use as a filter: [https://www.wireshark.org/docs/dfref/x/x509sat.html](https://www.wireshark.org/docs/dfref/x/x509sat.html)

<h3 id="7-is-the-host-infected-yesno">7 . Is the host Infected (Yes/No)?</h3>

#### Answer: {#answer-6}

Yes, otherwise why would Santa be having problems?!?!

<h2 id="12-find-the-next-objective">1.2 Find the Next Objective</h2>

This is the second objective in the Tolkien Ring, which directly tells you what needs to be done.  Go back to Dusty Giftwrap and interact with them (i.e. click on them) a few times to find the next objective... Windows Event Logs!

<h2 id="13-windows-event-log">1.3 Windows Event Log</h2>

### Overview {#overview}

This is another objective that is a low barrier of entry.  The challenge is located in the Tolkien Ring Hall, just next to Dusty Giftwrap.  The console doesn't look like a Raspberry pi, but instead a rectangular computer screen with a black and white CLI.  Once the CLI is opened, be sure to use the `hint` functionality within the upper pane if you are lost.

<h3 id="1-what-monthdayyear-did-the-attack-take-place-for-example-09052021">1.  What month/day/year did the attack take place? For example, 09/05/2021</h3>

This one requires opening and looking at the log file before generating the command.  A quick review shows a format of lines that start with `Verbose MM/DD/YYYY`. Use that to filter the results, sort through all of them, and get a unique count (`uniq -c`) of each entry.  The last `sort` is used to order the final results with the most occurrences of the date at the very bottom.

```bash
grep 'Verbose' powershell.evtx.log | cut -d ' ' -f 1 | sort | uniq -c | sort
```
{: data-commands="1" }

#### Answer {#answer-7}

12/24/2022

<h3 id="2-an-attacker-got-a-secret-from-a-file-what-was-the-original-files-name">2. An Attacker got a secret from a file. What was the original file's name?</h3>

It mentions a file - and a common parameter in PowerShell to denote a file is `-Path`. We add a space before the `-Path` value in our grep to avoid any `*-Path` PowerShell commands:

```powershell
elf@d03f3a9179dc:~$ tac powershell.evtx.log | grep '$foo'
$foo = Get-Content .\Recipe| % {$_ -replace 'honey', 'fish oil'} $foo | Add-Content -Path 'recipe_updated.txt'
$foo = Get-Content .\Recipe| % {$_-replace 'honey','fish oil'} $foo | Add-Content -Path 'recipe_updated.txt'
$foo = Get-Content .\Recipe| % {$_-replace 'honey','fish oil'}
$foo | Add-Content -Path 'recipe_updated.txt'
$foo | Add-Content -Path 'Recipe.txt'
$foo = Get-Content .\Recipe| % {$_-replace 'honey','fish oil'}
$foo | Add-Content -Path 'Recipe.txt'
$foo = Get-Content .\Recipe| % {$_ -replace 'honey', 'fish oil'}
$foo | Add-Content -Path 'Recipe.txt'
$foo | Add-Content -Path 'Recipe'
```
{: data-label="Terminal transcript" }

We use `tac` instead of `cat` to print out the results in reverse order -PowerShell logs prepend new logs to the file, so `tac` allows us to view the results chronologically when reading from top to bottom, to read through the results more easily.  The results gives some insight into what might've been occurring, looks like someone was trying to update the `Recipe` file...

Answer: `Recipe`

<h3 id="3-the-contents-of-the-previous-file-were-retrieved-changed-and-stored-to-a-variable-by-the-attacker-submit-the-full-powershell-line-that-performed-only-these-actions">3. The contents of the previous file were retrieved, changed, and stored to a variable by the attacker. Submit the full PowerShell line that performed only these actions.</h3>

You'll find the answer to this question in the output of our question above. To break down the question:

#### The contents of the previous file (`Recipe`) were retrieved (`Get-Content`), {#the-contents-of-the-previous-file-recipe-were-retrieved-get-content}

Powershell prints files with the `Get-Content` command.

#### changed {#changed}

Typically you can look for a `For-Each`, but an alias for that command is  `% {}`. The command is looping through each word of the output, and changing the word honey to fish oil (`-replace 'honey','fish oil'`).

#### stored to a variable by the attacker {#stored-to-a-variable-by-the-attacker}

Powershell variables are prefixed with a `$`, of which `$foo` was in the output.

The output has two lines that are similar.  We want the first entry, with the space between the honey and fish oil (`'honey', 'fish oil'`).

#### Answer {#answer-8}

```powershell
$foo = Get-Content .\Recipe| % {$_ -replace 'honey', 'fish oil'} $foo | Add-Content -Path 'recipe_updated.txt'
```
{: data-commands="1" }

<h3 id="4-after-storing-the-altered-file-contents-into-the-variable-the-attacker-used-it-to-run-a-separate-command-that-wrote-the-modified-data-to-a-file-submit-the-full-powershell-line-that-performed-only-this-action">4. After storing the altered file contents into the variable, the attacker used it to run a separate command that wrote the modified data to a file. Submit the full PowerShell line that performed only this action.</h3>

#### Answer {#answer-9}

```powershell
$foo | Add-Content -Path 'Recipe.txt'
```
{: data-commands="1" }

<h3 id="5-what-was-the-name-of-the-file-that-was-edited">5. What was the name of the file that was edited:</h3>

#### Answer {#answer-10}

`Recipe.txt`

<h3 id="6-were-any-files-deleted-yesno">6. Were any files deleted (Yes/No)</h3>

The file was deleted by being rewritten.

#### Answer {#answer-11}

`Yes`

<h3 id="7-was-the-original-file-deleted-yesno">7. Was the original file deleted (Yes/No)</h3>

The original file was rewritten.

#### Answer {#answer-12}

`Yes`

<h3 id="8-what-is-the-event-id-of-the-log-that-shows-the-actual-command-line-used-to-delete-the-file">8 . What is the event ID of the log that shows the actual command line used to delete the file?</h3>

Add a flag to display 1 line before, switch back to `cat` so the most recent command deleting the file appears first. The Event ID is listed after the phrase `Microsoft-Windows-PowerShell`.

```powershell
elf@d01279575070:~$ cat powershell.evtx.log | grep '\$foo' -B 1
Verbose 12/24/2022 3:05:07 AM   Microsoft-Windows-PowerShell    4104    Execute a Remote Command       "Creating Scriptblock text (1 of 1):
$foo | Add-Content -Path 'Recipe'
--
<-- Truncated for brevity -->
```
{: data-label="Terminal transcript" }

#### Answer {#answer-13}

4104

<h3 id="9-is-the-secret-ingredient-compromised-yesno">9. Is the secret ingredient compromised (Yes/No)?</h3>

The secret ingredient was switched from `honey` to `fish oil`.

#### Answer {#answer-14}

`Yes`

<h3 id="10-what-is-the-secret-ingredient">10. What is the secret ingredient?</h3>

#### Answer {#answer-15}

`honey`

<h2 id="14-find-the-next-objective">1.4 Find the Next Objective</h2>

### Objective {#objective}

Talk to Fitzy Shortstack for the next objective.

### Walkthrough {#walkthrough}

Continue to move "deeper" - aka more to the right - into the Tolkien Ring Hall, chat with Grinchum along the way (optional), and find Fitzy Shortstack next to the Raspberry Pi on the ice near the ice monster. Chat with them to find the next objective...

<h2 id="15-suricata-regatta">1.5 Suricata Regatta</h2>

Find the Raspberry Pi in the Tolkien hall and click on it to launch the web console.  Read the instructions.

### Instructions {#instructions}

```text
Use your investigative analysis skills and the suspicious.pcap file to help develop Suricata rules for the elves!

There's a short list of rules started in suricata.rules in your home directory.

First off, the STINC (Santa's Team of Intelligent Naughty Catchers) has a lead for us.
They have some Dridex indicators of compromise to check out.
First, please create a Suricata rule to catch DNS lookups for adv.epostoday.uk.
Whenever there's a match, the alert message (msg) should read Known bad DNS lookup, possible Dridex infection.
Add your rule to suricata.rules

Once you think you have it right, run ./rule_checker to see how you've done!
As you get rules correct, rule_checker will ask for more to be added.

If you want to start fresh, you can exit the terminal and start again or cp suricata.rules.backup suricata.rules

Good luck, and thanks for helping save the North Pole!

elf@de38ec98aa33:~$ ls -al
```
{: data-label="Output" }

### Create Suricata Rule #1: Catching DNS Lookups {#create-suricata-rule-1-catching-dns-lookups}

#### Instructions/Reminder: {#instructionsreminder}

First, please create a Suricata rule to catch DNS lookups for `adv.epostoday.uk.`<br/>Whenever there's a match, the alert message (`msg`) should read **Known bad DNS lookup, possible Dridex infection.**<br/>Add your rule to `suricata.rules`

General syntax, found [here](https://suricata.readthedocs.io/en/suricata-6.0.0/rules/dns-keywords.html):

```text
alert dns any any -> any any (msg:"Test dns.query option"; dns.query; content:"google"; nocase; sid:1;)
```
{: data-label="Detection rule" }

Customized as requested:

```text
alert dns any any -> any any (msg:"Known bad DNS lookup, possible Dridex infection"; dns.query; content:"adv.epostoday.uk"; nocase; sid:133700;)
```
{: data-label="Detection rule" }

Paste the rule into the `suricata.rules` file, and run the `rule_checker`:

```bash
elf@de38ec98aa33:~$ echo 'alert dns any any -> any any (msg:"Known bad DNS lookup, possible Dridex infection"; dns.query; content:"adv.epostoday.uk"; nocase; sid:133700;)' >> suricata.rules
elf@de38ec98aa33:~$ ./rule_checker 
8/12/2022 -- 22:42:38 - <Notice> - This is Suricata version 6.0.8 RELEASE running in USER mode
8/12/2022 -- 22:42:38 - <Notice> - all 9 packet processing threads, 4 management threads initialized, engine started.
8/12/2022 -- 22:42:38 - <Notice> - Signal Received.  Stopping engine.
8/12/2022 -- 22:42:38 - <Notice> - Pcap-file module read 1 files, 5172 packets, 3941260 bytes
First rule looks good!

< -- Truncated -->  
```
{: data-commands="1,2" }

> Note: Be sure to read the whole output to see the `First rule looks good!` before panicing if you only read the last sentence of `Please Try Again!`. That error message is referring to the second rule... which we'll try now!

### Rule #2: Infected IP Address Communicates over HTTP {#rule-2-infected-ip-address-communicates-over-http}

#### Instructions {#instructions-1}

STINC thanks you for your work with that DNS record! In this PCAP, it points to 192.185.57.242.<br/>Develop a Suricata rule that alerts whenever the infected IP address 192.185.57.242 communicates with internal systems over HTTP.<br/>When there's a match, the message (msg) should read **Investigate suspicious connections, possible Dridex infection**

#### Rule {#rule}

```text
alert http 192.185.57.242 80 <> any any (msg:"Investigate suspicious connections, possible Dridex infection"; sid:133701; rev:1;)
```
{: data-label="Detection rule" }

Repeat the same steps to `echo` the rule to append the `suricata.rules` file, and run the `./rule_checker`.

### Rule #3: Bad Certificates {#rule-3-bad-certificates}

#### Instructions {#instructions-2}

We heard that some naughty actors are using TLS certificates with a specific **CN**.<br/>Develop a Suricata rule to match and alert on an SSL certificate for `heardbellith.Icanwepeh.nagoya`.<br/>When your rule matches, the message (msg) should read **Investigate bad certificates, possible Dridex infection**

#### Rule {#rule-1}

```text
alert tls any any <> any any (msg:"Investigate bad certificates, possible Dridex infection";tls.cert_subject; content:"CN=heardbellith.Icanwepeh.nagoya"; sid:133702; rev:1;)
```
{: data-label="Detection rule" }

### Rule #4: GZip Compressed Javascript `atob` {#rule-4-gzip-compressed-javascript-atob}

#### Instructions {#instructions-3}

OK, one more to rule them all and in the darkness find them.<br/>Let's watch for one line from the JavaScript: `let byteCharacters = atob`<br/>Oh, and that string might be GZip compressed - I hope that's OK!<br/>Just in case they try this again, please alert on that HTTP data with message **Suspicious JavaScript function, possible Dridex infection**

#### Rule {#rule-2}

```text
alert http any any <> any any (msg:"Suspicious JavaScript function, possible Dridex infection";file_data; content:"let byteCharacters = atob"; sid:133703; rev:1;)
```
{: data-label="Detection rule" }

## GLORRYYYYY - Tolkien Ring Achieved! {#glorryyyyytolkien-ring-achieved}

Once complete, you will have successfully received the first of 5 rings!

## More Walkthroughs {#more-walkthroughs}

Below are the other walkthroughs for the 2022 Holiday Hack Challenge:

<ul><li><a href="/posts/hhc-2022-orientation-walkthrough/">Orientation</a></li><li><a href="/posts/hhc-elfen-ring-walkthrough/">Elfen Ring</a> </li><li><a href="/posts/hhc-2022-web-ring-walkthrough/">Web Ring</a></li><li><a href="/posts/hhc-2022-cloud-ring-walkthrough/">Cloud Ring</a></li><li><a href="/posts/hhc-2022-ring-of-fire-walkthrough/">Ring of Fire</a></li></ul>
