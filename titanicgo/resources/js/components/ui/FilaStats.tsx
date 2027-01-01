import type { ReactNode } from 'react'
import { cn } from './cn'

/**
 * La fila de indicadores de arriba de una pantalla.
 *
 * En movil van de dos en dos, compactas: se ven todas de un vistazo sin
 * deslizar, y apiladas de a una empujaban la tabla fuera de la pantalla.
 * Desde sm, una grilla que acomoda 3 o 4 por fila.
 *
 * La usan ListPage y las pantallas que arman su propio encabezado (Mi Caja,
 * el estado de resultados): asi todas se ven igual en el telefono.
 */
export function FilaStats({ children, className }: { children: ReactNode; className?: string }) {
  return (
    <section
      className={cn(
        'grid grid-cols-2 gap-2.5',
        // Si quedan impares, la última ocupa todo el ancho: un monto largo no se corta.
        'max-sm:[&>*:last-child:nth-child(odd)]:col-span-2',
        // auto-fit: la fila acomoda 3 o 4 tarjetas sin que la vista lo declare.
        'sm:grid-cols-[repeat(auto-fit,minmax(13rem,1fr))] sm:gap-4',
        className,
      )}
    >
      {children}
    </section>
  )
}
