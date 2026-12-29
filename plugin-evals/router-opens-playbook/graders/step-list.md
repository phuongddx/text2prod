---
type: regex
target: trace
pattern: '"type":"assistant".*?(?:"name":"(?:TaskCreate|TodoWrite)","input":\{|"type":"text","text":".*?(?:1[.)] |- )).*?Reproduce it yourself(?:.*?|[\s\S]*?"type":"assistant".*?"name":"TaskCreate".*?)verification-before-completion'
---
