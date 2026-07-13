const fs = require('fs');
try{
fs.writeFileSync('data/test.txt', 'Hello, World secara synchronus');
} catch(e){
    console.log(e);
}