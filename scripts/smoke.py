#!/usr/bin/env python3
"""Verify model identity and inference against an Inkling recipe endpoint."""
import argparse
import json
from urllib.request import Request, urlopen


def run(base, model):
    def call(path, payload=None):
        request = Request(base.rstrip('/') + path, data=None if payload is None else json.dumps(payload).encode(),
                          headers={'Content-Type': 'application/json'})
        with urlopen(request, timeout=60) as response:
            return json.load(response)

    def chat(prompt, **extras):
        data = dict(model=model, messages=[dict(role='user', content=prompt)], temperature=0, max_tokens=512)
        data.update(extras)
        return call('/chat/completions', data)['choices'][0]['message']

    if model not in {item['id'] for item in call('/models')['data']}:
        raise ValueError(f'{model} not advertised')
    if chat('Reply with exactly SPARK_OK')['content'].strip() != 'SPARK_OK':
        raise ValueError('Unexpected chat response')
    if json.loads(chat('Return a JSON object with the boolean field ok set to true.',
                       response_format={'type': 'json_object'})['content']) != {'ok': True}:
        raise ValueError('Unexpected structured response')
    name = 'echo_value'
    tool = {'type': 'function', 'function': {'name': name, 'parameters': {'type': 'object',
        'properties': {'value': {'type': 'string'}}, 'required': ['value'], 'additionalProperties': False}}}
    calls = chat('Call echo_value with value spark.', tools=[tool],
                 tool_choice={'type': 'function', 'function': {'name': name}})['tool_calls']
    if len(calls) != 1 or calls[0]['function']['name'] != name or json.loads(calls[0]['function']['arguments']) != {'value': 'spark'}:
        raise ValueError('Unexpected tool call')
    print(f'{model}: model list, chat, JSON and tool call passed')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--base-url', default='http://127.0.0.1:8002/v1')
    parser.add_argument('--model', default="qwen4-35b-a3b")
    args = parser.parse_args()
    run(args.base_url, args.model)
