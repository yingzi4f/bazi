// Node.js测试lunar.js库
const fs = require('fs');
const path = require('path');

// 读取lunar.js文件
const lunarCode = fs.readFileSync(path.join(__dirname, 'lunar.js'), 'utf8');

// 在全局作用域中执行lunar.js
eval(lunarCode);

// 测试函数
function testLunarCalculation(year, month, day, hour, minute, timezone = 8) {
    try {
        console.log(`\n=== 测试: ${year}年${month}月${day}日 ${hour}:${minute} ===`);
        
        // 创建日期对象并应用时区偏移
        const solarDate = new Date(year, month - 1, day, hour, minute);
        const timezoneOffset = parseInt(timezone);
        const adjustedDate = new Date(solarDate.getTime() - (timezoneOffset - 8) * 60 * 60 * 1000);

        console.log(`原始日期: ${solarDate}`);
        console.log(`调整后日期: ${adjustedDate}`);

        // 使用lunar.js计算
        const solar = Solar.fromDate(adjustedDate);
        const lunar = solar.getLunar();
        
        // 获取八字
        const baZi = lunar.getBaZi();
        const yearGanZhi = baZi[0];
        const monthGanZhi = baZi[1];
        const dayGanZhi = baZi[2];
        const hourGanZhi = baZi[3];

        console.log(`八字: ${yearGanZhi} ${monthGanZhi} ${dayGanZhi} ${hourGanZhi}`);
        console.log(`日主: ${dayGanZhi.charAt(0)}`);
        
        // 农历信息
        console.log(`农历: ${lunar.getYearInChinese()}年${lunar.getMonthInChinese()}月${lunar.getDayInChinese()}`);
        console.log(`生肖: ${lunar.getYearShengXiao()}`);
        
        return {
            year: yearGanZhi,
            month: monthGanZhi,
            day: dayGanZhi,
            hour: hourGanZhi,
            dayMaster: dayGanZhi.charAt(0)
        };
        
    } catch (error) {
        console.error('计算错误:', error);
        return null;
    }
}

// 测试用例
const testCases = [
    { year: 1990, month: 5, day: 15, hour: 10, minute: 0 },
    { year: 2001, month: 8, day: 8, hour: 12, minute: 0 },
    { year: 1985, month: 3, day: 20, hour: 14, minute: 30 },
    { year: 2000, month: 1, day: 1, hour: 0, minute: 0 },
    { year: 1995, month: 12, day: 25, hour: 23, minute: 59 }
];

console.log('=== lunar.js 八字计算测试 ===');

testCases.forEach((testCase, index) => {
    testLunarCalculation(testCase.year, testCase.month, testCase.day, testCase.hour, testCase.minute);
});

console.log('\n=== 测试完成 ===');
