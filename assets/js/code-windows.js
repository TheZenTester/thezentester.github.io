(() => {
  const icons = {
    python: 'fab fa-python', javascript: 'fab fa-js', html: 'fab fa-html5',
    http: 'fas fa-globe', json: 'fas fa-code', text: 'fas fa-align-left',
    php: 'fab fa-php', xml: 'fas fa-code', sql: 'fas fa-database',
    bash: 'fas fa-terminal', powershell: 'fas fa-terminal'
  };

  // Only inspect author-marked input lines. A copied command must not include
  // its prompt, even when Rouge split the prompt into several colored tokens.
  const shellPrompt = /^(?:❯|\$|PS>|└─[$#]|\[~\]\$|(?:\([\w.-]+\) )?[\w.@-]+:\S*[$#]|sqlite>| +\.\.\.>) /;
  // A pasted console prompt can change with the session. Stop at its first
  // delimiter so any later ">" characters stay part of the input.
  const consolePrompt = /^[^>\n]*>[ \t]+(?=\S)/;

  function markInput(row, defaultPrompt, pattern) {
    const prompt = row.textContent.match(pattern)?.[0];
    row.classList.add('command');
    row.dataset.prefix = prompt ? prompt.trimEnd() : defaultPrompt;
    if (row.dataset.prefix.length > 1) row.classList.add('with-context');
    if (!prompt) return;

    let left = prompt.length;
    for (const token of row.childNodes) {
      const length = token.textContent.length;
      token.textContent = token.textContent.slice(left);
      left -= length;
      if (left <= 0) break;
    }
  }

  // Rouge may color a token across multiple lines. Keep the token classes
  // on each fragment so wrapped lines stay aligned with a single gutter.
  function splitLines(pre) {
    const rows = [document.createElement('span')];
    for (const token of pre.childNodes) {
      token.textContent.split('\n').forEach((part, index) => {
        if (index) rows.push(document.createElement('span'));
        if (!part) return;
        const fragment = token.cloneNode(false);
        fragment.textContent = part;
        rows.at(-1).append(fragment);
      });
    }
    if (!rows.at(-1).hasChildNodes()) rows.pop();
    return rows;
  }

  function control(label, icon, action) {
    const button = document.createElement('button');
    button.type = 'button';
    button.title = label;
    button.setAttribute('aria-label', label);
    const glyph = document.createElement('i');
    glyph.className = 'fas fa-' + icon;
    glyph.setAttribute('aria-hidden', 'true');
    button.append(glyph);
    button.addEventListener('click', action);
    return button;
  }

  function addCommandCopy(row, command, number) {
    const label = 'Copy command ' + number;
    let timer;
    const button = control(label, 'copy', async () => {
      clearTimeout(timer);
      try {
        await navigator.clipboard.writeText(command);
        feedback('Copied command ' + number, 'check');
      } catch {
        feedback('Copy failed. Select the command to copy it manually.', 'triangle-exclamation');
      }
      timer = setTimeout(() => feedback(label, 'copy'), 2000);
    });

    function feedback(message, icon) {
      button.title = message;
      button.setAttribute('aria-label', message);
      button.firstChild.className = 'fas fa-' + icon;
    }

    button.className = 'command-copy';
    row.append(button);
  }

  function addControls(box, header, copy) {
    const body = box.querySelector('.highlight');
    const controls = document.createElement('div');
    controls.className = 'window-buttons';
    const actions = document.createElement('div');
    actions.className = 'window-actions';

    function wrap(on) {
      box.classList.toggle('wrapped', on);
      wrapping.setAttribute('aria-pressed', String(on));
    }

    function fold(hidden) {
      body.hidden = hidden;
      minimize.setAttribute('aria-expanded', String(!hidden));
      minimize.title = hidden ? 'Restore code' : 'Minimize code';
      minimize.setAttribute('aria-label', minimize.title);
      minimize.firstChild.className = hidden ? 'fas fa-plus' : 'fas fa-minus';
    }

    function reset() {
      if (box.popover) box.hidePopover();
      fold(false);
      wrap(true);
      body.scrollTo(0, 0);
    }

    const close = control('Reset code view', 'xmark', reset);
    const minimize = control('Minimize code', 'minus', () => {
      if (box.popover) box.hidePopover();
      fold(!body.hidden);
    });
    // A popover moves into the top layer. Reserve its space in the article
    // so opening even a long script doesn't move the reader's scroll position.
    const placeholder = document.createElement('div');
    placeholder.setAttribute('aria-hidden', 'true');
    const expand = control('Expand code', 'expand', () => {
      fold(false);
      if (box.popover) return box.hidePopover();
      placeholder.style.height = box.offsetHeight + 'px';
      placeholder.style.marginBlock = getComputedStyle(box).marginBlock;
      box.before(placeholder);
      box.popover = 'auto';
      box.showPopover();
    });
    expand.hidden = !box.showPopover;
    box.addEventListener('toggle', event => {
      const open = event.newState === 'open';
      if (!open) {
        box.removeAttribute('popover');
        placeholder.remove();
      }
      expand.setAttribute('aria-pressed', String(open));
      expand.firstChild.className = open ? 'fas fa-compress' : 'fas fa-expand';
      expand.title = open ? 'Restore size' : 'Expand code';
      expand.setAttribute('aria-label', expand.title);
    });
    const wrapping = control('Wrap long lines', 'arrow-turn-down', () => {
      fold(false);
      wrap(!box.classList.contains('wrapped'));
    });

    // Keep Chirpy's clipboard as the only direct button child of the header.
    controls.append(close, minimize, expand);
    actions.append(wrapping);
    header.prepend(controls);
    header.insertBefore(actions, copy);
    wrap(true);
    fold(false);
  }

  function enhance(header) {
    const box = header.parentElement;
    const pre = box.querySelector('.rouge-code pre');
    const copy = header.querySelector('button');
    const label = header.querySelector('[data-label-text]');
    if (!pre || !copy || !label) return;

    const language = [...box.classList].find(c => c.startsWith('language-'))?.slice(9);
    const commands = new Set(box.dataset.commands?.split(',').map(Number));
    const terminal = commands.size > 0;
    const ps = ['powershell', 'ps1', 'pwsh'].includes(language);
    const http = language === 'http';
    const rows = splitLines(pre);
    if (!rows.length || [...commands].some(n => !rows[n - 1])) return;

    const consoleName = box.dataset.console;
    let title = consoleName || box.dataset.label || label.dataset.labelText;
    if (!consoleName && !box.dataset.label && !box.hasAttribute('file')) {
      if (ps) title = 'PowerShell';
      else if (terminal) title = 'Bash';
      else if (http) title = pre.textContent.trimStart().startsWith('HTTP/') ? 'HTTP response' : 'HTTP request';
    }
    label.dataset.labelText = title;
    label.title = title;
    label.querySelector('i').className = (terminal ? 'fas fa-terminal' : icons[language] || 'fas fa-code') + ' fa-fw';

    const source = pre.textContent;
    const input = [];
    rows.forEach((row, index) => {
      row.className = 'code-line';
      if (commands.has(index + 1)) {
        if (consoleName) markInput(row, '>', consolePrompt);
        else markInput(row, ps ? 'PS>' : title === 'SQLite' ? 'sqlite>' : '$', shellPrompt);
        input.push(row.textContent);
        if (commands.size > 1) addCommandCopy(row, row.textContent, input.length);
      } else if (!terminal) {
        row.dataset.prefix = String(index + 1);
      }
    });
    // ClipboardJS prefers explicit text over the table. Prompts, line numbers
    // and soft wraps remain purely visual. Preserve the full original for files.
    copy.dataset.clipboardText = terminal ? input.join('\n') : source;
    copy.title = terminal ? 'Copy ' + (input.length === 1 ? 'command' : 'all commands') :
      http ? 'Copy ' + title : 'Copy code';
    copy.setAttribute('aria-label', copy.title);
    if (copy.hasAttribute('data-bs-original-title')) copy.dataset.bsOriginalTitle = copy.title;
    pre.replaceChildren(...rows);
    box.classList.add('code-window', terminal ? 'terminal' : 'numbered');
    box.style.setProperty('--gutter', (String(rows.length).length + 2) + 'ch');
    addControls(box, header, copy);
  }

  document.querySelectorAll('article .code-header').forEach(enhance);
})();
