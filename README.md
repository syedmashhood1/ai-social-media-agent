# AI Social Media Agent

An n8n agent for the **IEC Agentic AI Society**. It takes one idea or one link, writes a LinkedIn post, an X post, and an Instagram caption in that voice, makes one matching image, and records the drafts on an approval sheet. A second workflow copies a row into the scheduled sheet only after a person types `yes`.

The brand is the student society for this course. If you have your own brand or a friend's business, change `brand-brief.md` and the system prompt inside **Prepare source** and **Prepare 10 ideas** before you submit. The checklist in **Score drafts** has to match the new rules.

## Decisions

- **n8n, not a Python script.** The loop is three workflows you can import and click through: write, approve, evaluate.
- **The brand brief is in the prompt, and the same rules are checked in code.** The model is asked to follow the brief. **Score drafts** then measures length, the banned-word list, the call to action, and the Instagram hashtags. A draft does not pass because the model says it did.
- **Approval is a sheet, not email or Slack.** Email and Slack need extra accounts. On a fresh machine the only secret is an OpenAI key, which stays in an n8n credential and is not in this repo. The human approval is the `decision` column in `data/approval-sheet.csv`.
- **Nothing is scheduled before that yes.** The first workflow appends a row with `decision` left blank. `data/scheduled-posts.csv` changes only when you run **Schedule approved posts**, and that workflow copies only rows whose `decision` is `yes`.
- **A link is fetched, then stripped to text.** If the page does not load, the URL itself is the source, so the run still finishes.
- **The image is one DALL·E 3 picture.** If image generation fails, the text row is still saved and `image_url` is empty, so you can reject it.
- **The 10-idea evaluation does not make images and does not touch the sheet.** It scores the three drafts only, which is what the pass rate is about, and it avoids ten extra image calls.

## Checklist

A draft passes only when every rule below is true.

| Check | LinkedIn | X | Instagram |
|---|---|---|---|
| Length | 400 to 1300 characters | 20 to 280 characters | 80 to 900 characters |
| Brand | contains `IEC` | contains `IEC` | contains `IEC` |
| Call to action | exact phrase `Join the next lab` | exact phrase `Join the next lab` | exact phrase `Join the next lab` |
| Banned words | none of the words in `brand-brief.md` | same | same |
| Hashtags | — | — | 3 to 5, including `#IEC`, `#AgenticAI`, and `#StudentLab` |

An idea passes only when all three drafts pass.

- **Idea pass rate** = ideas that passed / 10
- **Draft pass rate** = drafts that passed / 30

## Evaluation

Not run yet. After you run **Evaluate 10 ideas**, open the **Pass rate** node and paste its `readmeLine` here, replacing this paragraph.

Idea pass rate: pending.

Draft pass rate: pending.

The same ten ideas are listed in `evaluation/ideas.json`. The run writes the full breakdown to `evaluation/latest-results.json`.

## Demo video

Paste the unlisted YouTube or Google Drive link here.

Shot list for the two minutes:

1. Submit one idea on the form.
2. Show the three drafts and the checklist line on the completion page.
3. Open `data/approval-sheet.csv` and show that `decision` is blank.
4. Type `yes`, run **Schedule approved posts**, and open `data/scheduled-posts.csv`.
5. Say that the scheduled file did not change until that yes.

## What each node does

**AI Social Media Agent**

| Node | Job |
|---|---|
| Idea form | Asks for one idea or one link |
| Check folder | Stops with a clear error if n8n was not started by `start-n8n.ps1` |
| Normalize input | Decides whether the text is a URL |
| Is link / Fetch link | Downloads a URL and keeps going if the download fails |
| Prepare source | Turns a page into plain text and builds the brand prompt |
| Write drafts | Asks `gpt-4o-mini` for the three posts and an image prompt as JSON |
| Score drafts | Applies the checklist |
| Make image | Makes one square DALL·E 3 image |
| Build sheet row / Sheet line / Append approval sheet | Adds one row with a blank `decision` |
| Saved notice | Tells you the row is waiting and nothing is scheduled |

**Schedule approved posts** reads the approval sheet and writes `scheduled-posts.csv` from the `yes` rows only. `Yes` and `YES` count. A blank cell does not.

**Evaluate 10 ideas** runs the same prompt and the same checklist on the ten ideas, then saves the pass rate.

## Run it on a fresh machine

You need Node.js 20 or newer, n8n, and an OpenAI API key. Do not put the key in a file in this folder.

1. Open PowerShell in this folder and start n8n with the project path set:

```powershell
.\start-n8n.ps1
```

Leave that window open. n8n is at http://localhost:5678

2. In n8n, create a credential named **OpenAI account** (Credentials → OpenAI) and paste your API key there.

3. Import these files with the menu **Workflows → Import from file**:

- `workflows/social-media-agent.json`
- `workflows/schedule-approved-posts.json`
- `workflows/evaluate-10-ideas.json`

4. On each **OpenAI** node (**Write drafts** and **Make image**), choose the OpenAI credential. There are two **Write drafts** nodes, one in the agent workflow and one in the evaluation workflow.

5. One full run:

- Open **AI Social Media Agent**, click **Test workflow**, and submit the form URL it shows. Use one sentence, or a link that starts with `https://`.
- Wait for the completion page. It prints the checklist result.
- Open `data/approval-sheet.csv`. The new row has an empty `decision`.
- Type `yes` in that cell and save the file.
- Open **Schedule approved posts** and click **Test workflow**.
- Open `data/scheduled-posts.csv`. The row is there only now.

6. The ten-idea score:

- Open **Evaluate 10 ideas** and click **Test workflow**. It calls the model ten times, so give it a few minutes.
- Copy `readmeLine` from the **Pass rate** node into the Evaluation section above.
- The same text is in `evaluation/latest-results.json`.

Start n8n with `start-n8n.ps1` every time. If you start it another way, `SOCIAL_AGENT_DIR` is empty and **Check folder** stops the run before it writes a file.

## Submit

Git is not installed on this machine yet. After you install it, from this folder:

```powershell
git init
git add .
git commit -m "Add the social media agent workflows"
```

Push the folder to GitHub. Do not commit an API key. Then put the repo URL on Google Classroom.

Record the two-minute demo, upload it unlisted to YouTube or to Google Drive, and paste the link in the Demo video section above.
