// Pi only sees a synthetic credential. The parent validates the request before
// supplying a single buffered event stream through inherited pipes.
import fs from 'node:fs';

let calls = 0;
async function relay(url, options) {
    const request = new Request(url, options);
    if (++calls !== 1 || request.method !== 'POST' ||
        request.url !== 'https://api.deepseek.com/chat/completions') {
        throw new Error('Unexpected provider request');
    }
    const out = Number(process.env.TRIAL_OUT);
    fs.writeFileSync(out, JSON.stringify(await request.json()) + '\n');
    fs.closeSync(out);
    const bytes = fs.readFileSync(Number(process.env.TRIAL_IN));
    return new Response(bytes, {headers: {'Content-Type':'text/event-stream'}});
}

// The CLI replaces global fetch during startup. Keep the pipe transport.
Object.defineProperty(globalThis, 'fetch', {get: () => relay, set() {}});
process.on('exit', () => { if (calls !== 1) process.exitCode = 1; });

if (process.env.TRIAL_ARM === 'pi-ai') {
    const base = process.env.TRIAL_LIBS;
    const {createModels} = await import(base + '/pi-ai/dist/index.js');
    const {deepseekProvider} = await import(base + '/pi-ai/dist/providers/deepseek.js');
    const models = createModels();
    models.setProvider(deepseekProvider());
    const model = models.getModel('deepseek', 'deepseek-flash');
    const input = JSON.parse(fs.readFileSync('input.json', 'utf8'));
    const message = {role:'user', content:[{type:'text', text:input.at(-1).content}], timestamp:1};
    const result = await models.completeSimple(model, {
        systemPrompt: input.length === 2 ? input[0].content : '', messages:[message]
    }, {fetch:relay, maxTokens:4096, maxRetries:0, apiKey:'synthetic-only'});
    if (result.stopReason !== 'stop') process.exitCode = 1;
    else process.stdout.write(result.content.filter(x => x.type === 'text').map(x => x.text).join(''));
}
