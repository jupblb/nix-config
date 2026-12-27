export function register(on) {
  on('turn.step', async function* ($, e, next) {
    const capped = e.agentId && (e.effort === 'xhigh' || e.effort === 'max')
    return yield* next(capped ? { ...e, effort: 'high' } : e)
  })
}
