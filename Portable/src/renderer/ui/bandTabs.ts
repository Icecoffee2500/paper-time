/**
 * Tabs across the head of a band (1.1.3, the Mac's `BandTabs`): equal tabs in
 * a tinted track, and one pill that travels to the tab chosen. The sidebar's
 * groups, the inspector's four tabs and a paper's reading status wear it.
 */
import { el, on } from '../dom.js'
import { iconNode, type IconName } from '../icons.js'

export interface BandTab<T extends string> { id: T; title: string; icon?: IconName }

export interface BandTabs<T extends string> {
  node: HTMLElement
  /** The tabs and the one chosen, as they are now. */
  update: (tabs: BandTab<T>[], selected: T) => void
}

export function buildBandTabs<T extends string>(choose: (id: T) => void, { fills = true, label }: { fills?: boolean; label?: string } = {}): BandTabs<T> {
  const pill = el('div', { class: 'band-tabs-pill', 'aria-hidden': 'true' })
  const node = el('div', { class: fills ? 'band-tabs fills' : 'band-tabs', role: 'tablist' }, [pill])
  if (label) node.setAttribute('aria-label', label)
  let shape = ''
  let chosen: T | null = null
  const buttons = new Map<T, HTMLElement>()

  function place(travel: boolean) {
    const button = chosen === null ? undefined : buttons.get(chosen)
    if (!button || !button.isConnected || button.offsetWidth === 0) {
      pill.dataset.on = 'false'
      return
    }
    pill.classList.toggle('still', !travel || pill.dataset.on !== 'true')
    pill.dataset.on = 'true'
    pill.style.transform = `translateX(${button.offsetLeft}px)`
    pill.style.width = `${button.offsetWidth}px`
  }

  function update(tabs: BandTab<T>[], selected: T) {
    const next = tabs.map((tab) => `${tab.id}|${tab.title}|${tab.icon ?? ''}`).join('\n')
    const rebuilt = next !== shape
    if (rebuilt) {
      shape = next
      buttons.clear()
      node.replaceChildren(pill)
      for (const tab of tabs) {
        const button = el('button', { class: 'band-tab', role: 'tab', 'data-tab': tab.id })
        const glyph = tab.icon ? iconNode(tab.icon) : null
        if (glyph) button.append(el('span', { class: 'band-tab-icon' }, [glyph]))
        button.append(el('span', { class: 'band-tab-title', text: tab.title }))
        on(button, 'click', () => choose(tab.id))
        buttons.set(tab.id, button)
        node.append(button)
      }
    }
    const moved = chosen !== selected
    chosen = selected
    for (const [id, button] of buttons) button.setAttribute('aria-selected', String(id === selected))
    place(!rebuilt && moved)
  }

  new ResizeObserver(() => place(false)).observe(node)
  return { node, update }
}
