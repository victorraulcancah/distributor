import { useEffect, useState } from 'react'
import type { ReactNode } from 'react'
import { createPortal } from 'react-dom'
import type { LucideIcon } from 'lucide-react'
import { Check, Monitor, Moon, SlidersHorizontal, Sun, X } from 'lucide-react'
import { cn } from '../ui'
import { useTema } from '../../lib/tema'
import type { Tema } from '../../lib/tema'
import type { FormatoNavegacion, LadoNavegacion, PosicionPestanas, PreferenciasNavegacion } from './formatoNavegacion'

const TEMAS: { id: Tema; etiqueta: string; icono: LucideIcon }[] = [
  { id: 'claro', etiqueta: 'Claro', icono: Sun },
  { id: 'oscuro', etiqueta: 'Oscuro', icono: Moon },
  { id: 'sistema', etiqueta: 'Sistema', icono: Monitor },
]

const FORMATOS: { id: FormatoNavegacion; etiqueta: string }[] = [
  { id: 'lateral', etiqueta: 'Menú lateral' },
  { id: 'barra', etiqueta: 'Barra inferior' },
  { id: 'superior', etiqueta: 'Barra superior' },
]

const LADOS: { id: LadoNavegacion; etiqueta: string }[] = [
  { id: 'izquierda', etiqueta: 'Izquierda' },
  { id: 'derecha', etiqueta: 'Derecha' },
]

const POSICIONES_PESTANAS: { id: PosicionPestanas; etiqueta: string }[] = [
  { id: 'arriba', etiqueta: 'Arriba' },
  { id: 'izquierda', etiqueta: 'Izquierda' },
  { id: 'derecha', etiqueta: 'Derecha' },
]

function Seccion({ titulo, className, children }: { titulo: string; className?: string; children: ReactNode }) {
  return (
    <section className={cn('space-y-2.5', className)}>
      <h3 className="text-[11px] font-bold tracking-[0.08em] text-ink-soft uppercase">{titulo}</h3>
      {children}
    </section>
  )
}

/** Riel gris con una cápsula blanca que se desliza hasta la opción elegida. */
function Segmentos({ valor, onElegir }: { valor: Tema; onElegir: (t: Tema) => void }) {
  const indice = Math.max(
    0,
    TEMAS.findIndex((t) => t.id === valor),
  )
  return (
    <div role="radiogroup" aria-label="Tema" className="relative grid grid-cols-3 rounded-2xl bg-surface-alt p-1">
      <span
        aria-hidden="true"
        className="absolute inset-y-1 left-1 w-[calc((100%-0.5rem)/3)] rounded-xl bg-surface shadow-sm ring-1 ring-line transition-transform duration-200 ease-out"
        style={{ transform: `translateX(${indice * 100}%)` }}
      />
      {TEMAS.map((t) => (
        <button
          key={t.id}
          type="button"
          role="radio"
          aria-checked={valor === t.id}
          onClick={() => onElegir(t.id)}
          className={cn(
            'relative z-10 flex cursor-pointer items-center justify-center gap-1.5 rounded-xl py-2 text-sm transition-colors',
            valor === t.id ? 'font-semibold text-ink' : 'text-ink-muted hover:text-ink',
          )}
        >
          <t.icono size={15} className={valor === t.id ? 'text-[rgb(var(--sys-ink-rgb))]' : undefined} />
          {t.etiqueta}
        </button>
      ))}
    </div>
  )
}

/** Tarjeta con un dibujo de la pantalla: se entiende dónde queda cada cosa sin leer. */
function Vista<T extends string>({
  id,
  etiqueta,
  valor,
  onElegir,
  children,
}: {
  id: T
  etiqueta: string
  valor: T
  onElegir: (v: T) => void
  children: ReactNode
}) {
  const elegida = valor === id
  return (
    <button
      type="button"
      role="radio"
      aria-checked={elegida}
      onClick={() => onElegir(id)}
      className={cn(
        'group relative flex cursor-pointer flex-col gap-2 rounded-2xl border p-2 text-left transition-all',
        elegida
          ? 'border-[rgb(var(--sys-rgb))] bg-[rgb(var(--sys-rgb)/0.06)] ring-2 ring-[rgb(var(--sys-rgb)/0.2)]'
          : 'border-line hover:border-line-strong hover:bg-surface-alt',
      )}
    >
      <div className="relative aspect-[4/3] w-full overflow-hidden rounded-lg border border-line bg-surface-alt">
        {children}
      </div>
      <span className="flex items-center gap-1.5 px-0.5 text-xs">
        <span
          className={cn(
            'inline-flex size-4 shrink-0 items-center justify-center rounded-full border-2 transition-colors',
            elegida ? 'border-[rgb(var(--sys-rgb))] bg-[rgb(var(--sys-rgb))] text-white' : 'border-line-strong',
          )}
        >
          {elegida && <Check size={10} strokeWidth={3.5} />}
        </span>
        <span className={cn('truncate', elegida ? 'font-semibold text-ink' : 'text-ink-muted')}>{etiqueta}</span>
      </span>
    </button>
  )
}

// Piezas del dibujo: el color del módulo marca lo que cambia; lo demás, en gris.
const acento = 'bg-[rgb(var(--sys-rgb))]'
const suave = 'bg-[rgb(var(--sys-rgb)/0.35)]'

function Contenido({ className }: { className?: string }) {
  return (
    <div className={cn('absolute space-y-1', className)}>
      <div className="h-1.5 w-1/2 rounded-full bg-line-strong" />
      <div className="h-4 rounded bg-surface ring-1 ring-line" />
      <div className="h-4 rounded bg-surface ring-1 ring-line" />
    </div>
  )
}

function DibujoFormato({ formato, lado }: { formato: FormatoNavegacion; lado: LadoNavegacion }) {
  if (formato === 'lateral') {
    const derecha = lado === 'derecha'
    return (
      <>
        <div className={cn('absolute inset-y-0 w-1/4', acento, derecha ? 'right-0' : 'left-0')}>
          <div className="mx-1.5 mt-2 space-y-1">
            <div className="h-1 rounded-full bg-white/80" />
            <div className="h-1 rounded-full bg-white/50" />
            <div className="h-1 rounded-full bg-white/50" />
          </div>
        </div>
        <Contenido className={cn('top-2 bottom-2', derecha ? 'right-[30%] left-2' : 'right-2 left-[30%]')} />
      </>
    )
  }
  if (formato === 'superior') {
    return (
      <>
        <div className={cn('absolute inset-x-0 top-0 flex h-3 items-center gap-1 px-1.5', acento)}>
          <span className="h-1 w-3 rounded-full bg-white/80" />
          <span className="h-1 w-3 rounded-full bg-white/50" />
          <span className="h-1 w-3 rounded-full bg-white/50" />
        </div>
        <Contenido className="top-5 right-2 bottom-2 left-2" />
      </>
    )
  }
  return (
    <>
      <Contenido className="top-2 right-2 bottom-5 left-2" />
      <div className="absolute inset-x-[22%] bottom-1 flex h-2.5 items-center justify-center gap-1 rounded-full bg-surface ring-1 ring-line">
        <span className={cn('size-1.5 rounded-full', acento)} />
        <span className="size-1.5 rounded-full bg-line-strong" />
        <span className="size-1.5 rounded-full bg-line-strong" />
      </div>
    </>
  )
}

function DibujoPestanas({ posicion }: { posicion: PosicionPestanas }) {
  if (posicion === 'arriba') {
    return (
      <>
        <div className="absolute inset-x-2 top-1.5 flex gap-1">
          <span className={cn('h-2 w-5 rounded-t', acento)} />
          <span className="h-2 w-5 rounded-t bg-line-strong" />
          <span className="h-2 w-5 rounded-t bg-line-strong" />
        </div>
        <Contenido className="top-5 right-2 bottom-2 left-2" />
      </>
    )
  }
  const derecha = posicion === 'derecha'
  return (
    <>
      <div
        className={cn(
          'absolute top-1/2 w-1/4 -translate-y-1/2 space-y-1 rounded-md bg-surface p-1 ring-1 ring-line',
          derecha ? 'right-1.5' : 'left-1.5',
        )}
      >
        <div className={cn('h-1.5 rounded-sm', acento)} />
        <div className={cn('h-1.5 rounded-sm', suave)} />
        <div className="h-1.5 rounded-sm bg-line-strong" />
      </div>
      <Contenido className={cn('top-2 bottom-2', derecha ? 'right-[34%] left-2' : 'right-2 left-[34%]')} />
    </>
  )
}

function Interruptor({
  activo,
  onCambiar,
  titulo,
  detalle,
}: {
  activo: boolean
  onCambiar: (activo: boolean) => void
  titulo: string
  detalle: string
}) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={activo}
      onClick={() => onCambiar(!activo)}
      className="flex w-full cursor-pointer items-center justify-between gap-3 rounded-2xl bg-surface-alt px-3.5 py-2.5 text-left transition-colors hover:bg-[rgb(var(--sys-rgb)/0.06)]"
    >
      <span className="min-w-0">
        <span className="block text-sm font-medium text-ink">{titulo}</span>
        <span className="block text-xs text-ink-muted">{detalle}</span>
      </span>
      <span
        aria-hidden="true"
        className={cn('relative h-6 w-11 shrink-0 rounded-full transition-colors', activo ? acento : 'bg-line-strong')}
      >
        <span
          className={cn(
            'absolute top-0.5 size-5 rounded-full bg-white shadow transition-[left]',
            activo ? 'left-[1.375rem]' : 'left-0.5',
          )}
        />
      </span>
    </button>
  )
}

/**
 * Cómo se ve el sistema para esta persona, en un panel que entra por la derecha: el cambio se ve al instante en la
 * pantalla de al lado, sin botón de guardar. Se recuerda en este navegador.
 */
export function Preferencias({
  open,
  onClose,
  preferencias,
}: {
  open: boolean
  onClose: () => void
  preferencias: PreferenciasNavegacion
}) {
  const [tema, setTema] = useTema()
  const p = preferencias
  // Se monta un cuadro antes de deslizarlo: si no, entra de golpe sin animación.
  const [dentro, setDentro] = useState(false)

  useEffect(() => {
    if (!open) {
      setDentro(false)
      return
    }
    const cuadro = requestAnimationFrame(() => setDentro(true))
    const onKey = (e: KeyboardEvent) => e.key === 'Escape' && onClose()
    document.addEventListener('keydown', onKey)
    return () => {
      cancelAnimationFrame(cuadro)
      document.removeEventListener('keydown', onKey)
    }
  }, [open, onClose])

  if (!open) return null
  const destino = document.getElementById('modal-root') ?? document.body

  return createPortal(
    <div
      role="dialog"
      aria-modal="true"
      aria-label="Preferencias"
      className={cn(
        'fixed inset-0 z-50 flex justify-end bg-ink/30 backdrop-blur-[2px] transition-opacity duration-200',
        dentro ? 'opacity-100' : 'opacity-0',
      )}
      onMouseDown={(e) => e.target === e.currentTarget && onClose()}
    >
      <aside
        className={cn(
          'flex h-full w-full max-w-md flex-col overflow-hidden bg-surface shadow-panel transition-transform duration-300 ease-out sm:m-3 sm:h-[calc(100%-1.5rem)] sm:rounded-3xl',
          dentro ? 'translate-x-0' : 'translate-x-[105%]',
        )}
      >
        <header className="flex items-center gap-3 border-b border-line px-5 py-4">
          <span className="inline-flex size-10 items-center justify-center rounded-xl bg-[rgb(var(--sys-rgb)/0.12)] text-[rgb(var(--sys-ink-rgb))]">
            <SlidersHorizontal size={19} />
          </span>
          <div className="min-w-0 flex-1 leading-tight">
            <h2 className="text-base font-bold text-ink">Preferencias</h2>
            <p className="text-xs text-ink-muted">Se guardan en este navegador</p>
          </div>
          <button
            type="button"
            onClick={onClose}
            aria-label="Cerrar"
            className="cursor-pointer rounded-full p-1.5 text-ink-muted transition-colors hover:bg-surface-alt hover:text-ink"
          >
            <X size={18} />
          </button>
        </header>

        <div className="flex-1 space-y-6 overflow-y-auto px-5 py-5">
          <Seccion titulo="Apariencia">
            <Segmentos valor={tema} onElegir={setTema} />
          </Seccion>

          <Seccion titulo="Navegación">
            <div role="radiogroup" aria-label="Navegación" className="grid grid-cols-3 gap-2">
              {FORMATOS.map((f) => (
                <Vista key={f.id} id={f.id} etiqueta={f.etiqueta} valor={p.formato} onElegir={p.onFormato}>
                  <DibujoFormato formato={f.id} lado={p.lado} />
                </Vista>
              ))}
            </div>
            {p.formato === 'barra' && (
              <Interruptor
                activo={p.ocultarBarra}
                onCambiar={p.onOcultarBarra}
                titulo="Ocultar la barra"
                detalle="Aparece al acercar el mouse al borde de abajo"
              />
            )}
          </Seccion>

          {p.formato === 'lateral' && (
            <Seccion titulo="Lado del menú">
              <div role="radiogroup" aria-label="Lado del menú" className="grid grid-cols-2 gap-2">
                {LADOS.map((l) => (
                  <Vista key={l.id} id={l.id} etiqueta={l.etiqueta} valor={p.lado} onElegir={p.onLado}>
                    <DibujoFormato formato="lateral" lado={l.id} />
                  </Vista>
                ))}
              </div>
            </Seccion>
          )}

          {/* En el celular las pestañas van siempre arriba: no hay espacio para una columna. */}
          {p.formato !== 'lateral' && (
            <Seccion titulo="Pestañas" className="hidden md:block">
              <div role="radiogroup" aria-label="Pestañas" className="grid grid-cols-3 gap-2">
                {POSICIONES_PESTANAS.map((o) => (
                  <Vista key={o.id} id={o.id} etiqueta={o.etiqueta} valor={p.posPestanas} onElegir={p.onPosPestanas}>
                    <DibujoPestanas posicion={o.id} />
                  </Vista>
                ))}
              </div>
              {p.posPestanas !== 'arriba' && (
                <Interruptor
                  activo={p.ocultarPestanas}
                  onCambiar={p.onOcultarPestanas}
                  titulo="Ocultar las pestañas"
                  detalle="Aparecen al acercar el mouse al costado"
                />
              )}
            </Seccion>
          )}
        </div>
      </aside>
    </div>,
    destino,
  )
}
