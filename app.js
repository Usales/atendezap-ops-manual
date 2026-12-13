/** Copy-to-clipboard + nav highlight + no-ar runner */

function textFromCmd(el) {
  const pre = el.querySelector('pre')
  return (pre?.textContent || '').replace(/\n$/, '')
}

function bindCopyButtons(root = document) {
  root.querySelectorAll('[data-cmd]').forEach((block) => {
    const btn = block.querySelector('[data-copy]')
    if (!btn || btn.dataset.bound) return
    btn.dataset.bound = '1'
    btn.addEventListener('click', async () => {
      const text = textFromCmd(block)
      try {
        await navigator.clipboard.writeText(text)
        btn.textContent = 'Copiado'
        btn.classList.add('copied')
        setTimeout(() => {
          btn.textContent = 'Copiar'
          btn.classList.remove('copied')
        }, 1600)
      } catch {
        btn.textContent = 'Falhou'
      }
    })
  })
}

bindCopyButtons()

const links = [...document.querySelectorAll('.nav a')]
const sections = links
  .map((a) => document.querySelector(a.getAttribute('href')))
  .filter(Boolean)

function syncNav() {
  const y = window.scrollY + 120
  let current = sections[0]
  for (const s of sections) {
    if (s.offsetTop <= y) current = s
  }
  links.forEach((a) => {
    a.classList.toggle('active', a.getAttribute('href') === `#${current.id}`)
  })
}

window.addEventListener('scroll', syncNav, { passive: true })
syncNav()

const MANUAL =
  'c:\\Users\\gabri\\Desktop\\Desenvolvimento\\atendezap-ops-manual'

function buildRunnerCommand() {
  const pre = document.getElementById('runner-pre')
  if (!pre) return

  const mode =
    document.querySelector('input[name="no-ar-mode"]:checked')?.value || 'ambos'
  const fixo = document.getElementById('tunel-fixo')?.checked

  const flags = []
  if (mode === 'servidor') flags.push('-SoServidor')
  if (mode === 'tunel') flags.push('-SoTunel')
  if (fixo && mode !== 'servidor') flags.push('-TunelFixo')

  const flagStr = flags.length ? ' ' + flags.join(' ') : ''
  pre.textContent = [
    `$Manual = "${MANUAL}"`,
    'Set-Location $Manual',
    `powershell -ExecutionPolicy Bypass -File .\\no-ar.ps1${flagStr}`,
  ].join('\n')
}

const runnerOpts = document.getElementById('runner-opts')
if (runnerOpts) {
  runnerOpts.querySelectorAll('input').forEach((input) => {
    input.addEventListener('change', buildRunnerCommand)
  })
  buildRunnerCommand()
}
