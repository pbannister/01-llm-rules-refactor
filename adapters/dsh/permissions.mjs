import { lstatSync } from 'node:fs'
import { resolve, relative, isAbsolute } from 'node:path'

// Limit this profile to the file tools whose targets can be checked individually.
function permits(job, call) {
    const file = call.arguments?.file_path
    if (!['read', 'edit', 'write'].includes(call.name) || typeof file !== 'string') return false
    if (!isAbsolute(file) || file !== resolve(file) || /[\\\x00-\x1f]/.test(file)) return false
    const path = relative(job.root, file)
    if (!path || path.startsWith('../') || path === '..') return false
    let current = job.root
    for (const part of path.split('/')) {
        if (part === '.git' || part === 'skills.in') return false
        current = resolve(current, part)
        const stat = lstatSync(current, {throwIfNoEntry: false})
        if (stat && !(stat.isDirectory() || (stat.isFile() && stat.nlink === 1))) return false
    }
    if (path === `${job.state}/active-episode.env`) return call.name === 'read'
    if (job.review.includes(path)) return call.name === 'read'
    if (/\.env(?:\.|$)/.test(path)) return false
    const inside = dir => path === dir || path.startsWith(`${dir}/`)
    if (inside(job.state) && !job.edits.includes(path)) return false
    if (call.name === 'read') return true
    if (path === 'AGENTS.md' || job.role === 'supervisor') return false
    if (job.role !== 'implementor') return job.edits.includes(path)
    return !inside(job.tasks) && !inside(job.records) && !(job.route === 'mixed' && path === job.todo)
}

export function apply(ctx, job) {
    ctx.on('tools/pre-execute', async (call, next) => {
        if (permits(job, call)) return next()
        return {kind: 'deny', reason: 'Episode permission denied'}
    }, {prepend: true})
}
