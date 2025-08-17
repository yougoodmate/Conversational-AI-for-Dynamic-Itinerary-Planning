from flask import Flask, request, jsonify
from flask_cors import CORS
import google.generativeai as genai
import json
import requests
import re
import logging

app = Flask(__name__)
CORS(app)

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class TNHeritageExplorer:
    def __init__(self, gemini_key: str):
        try:
            genai.configure(api_key=gemini_key)
            self.model = genai.GenerativeModel('gemini-1.5-flash')
            logger.info("Gemini model initialized successfully")
        except Exception as e:
            logger.error(f"Failed to initialize Gemini model: {str(e)}")
            raise

    def get_heritage_info(self, query: str, language: str = 'en') -> dict:
        """Get comprehensive information about any Tamil Nadu heritage site"""
        try:
            verification_result = self._is_in_tamilnadu(query, language)
            if not verification_result["is_valid"]:
                return {
                    "type": "error",
                    "response": {
                        "error": f"{query.title()} is not recognized as a heritage site in Tamil Nadu",
                        "suggestions": self._get_tn_suggestions(query, language),
                        "details": verification_result.get("message", "")
                    }
                }
            
            ai_response = self._get_ai_description(query, language)
            if "error" in ai_response:
                return {
                    "type": "error",
                    "response": ai_response
                }
            
            return {
                "type": "direct_match",
                "response": {
                    "name": query.title(),
                    "location": "Tamil Nadu",
                    **ai_response,
                    "sources": ["AI Generated"]
                }
            }
        except Exception as e:
            logger.error(f"Error in get_heritage_info: {str(e)}")
            return {
                "type": "error",
                "response": f"Failed to process request: {str(e)}"
            }
    
    def _is_in_tamilnadu(self, query: str, language: str) -> dict:
        """AI verification if place exists in Tamil Nadu"""
        try:
            prompt = f"""Is {query} a known heritage/cultural/tourist location in Tamil Nadu? 
            Respond ONLY with valid JSON in this exact format:
            {{"is_valid": boolean, "message": "brief explanation"}}"""
            
            if language == 'ta':
                prompt = f"""இது {query} தமிழ்நாட்டில் அறியப்பட்ட பாரம்பரிய/கலாச்சார/சுற்றுலா இடமா?
                JSON வடிவத்தில் மட்டும் பதிலளிக்கவும்:
                {{"is_valid": boolean, "message": "சுருக்கமான விளக்கம்"}}"""
            
            response = self.model.generate_content(
                prompt,
                generation_config={
                    "response_mime_type": "application/json",
                    "temperature": 0
                }
            )
            return json.loads(response.text)
        except Exception as e:
            logger.error(f"Verification error for {query}: {str(e)}")
            return {"is_valid": False, "message": str(e)}
    
    def _get_ai_description(self, query: str, language: str) -> dict:
        """Get rich AI-generated description"""
        try:
            prompt = f"""Provide detailed information about {query} in Tamil Nadu as VALID JSON with these exact keys:
            - "description": 3 paragraph overview
            - "historical_significance": 1 paragraph
            - "architecture": bullet points
            - "best_time_to_visit": seasons/months
            - "deity": if religious site (or null)
            - "unique_features": list
            
            Include specific facts only verified for Tamil Nadu. Output MUST be valid JSON."""
            
            if language == 'ta':
                prompt = f"""தமிழ்நாட்டில் உள்ள {query} பற்றிய விரிவான தகவலை JSON வடிவத்தில் வழங்கவும்:
                - "description": 3 பத்தி கண்ணோட்டம்
                - "historical_significance": 1 பத்தி
                - "architecture": புல்லட் பாயிண்ட்கள்
                - "best_time_to_visit": பருவங்கள்/மாதங்கள்
                - "deity": மத தளமாக இருந்தால் (அல்லது null)
                - "unique_features": பட்டியல்
                
                தமிழ்நாட்டிற்கு சரிபார்க்கப்பட்ட குறிப்பிட்ட உண்மைகளை மட்டும் சேர்க்கவும். வெளியீடு செல்லுபடியாகும் JSON ஆக இருக்க வேண்டும்."""
            
            response = self.model.generate_content(
                prompt,
                generation_config={
                    "temperature": 0.7,
                    "response_mime_type": "application/json"
                }
            )
            
            # Clean the JSON response
            json_str = response.text.strip()
            json_str = json_str.replace('```json', '').replace('```', '').strip()
            return json.loads(json_str)
        except Exception as e:
            logger.error(f"Description generation error for {query}: {str(e)}")
            return {"error": "Failed to get AI description", "details": str(e)}
    
    def _get_tn_suggestions(self, query: str, language: str) -> list:
        """Get similar Tamil Nadu heritage sites"""
        try:
            prompt = f"Suggest 3 Tamil Nadu heritage sites similar to {query}, as a bullet list"
            if language == 'ta':
                prompt = f"{query}க்கு ஒத்த 3 தமிழ்நாடு பாரம்பரிய தளங்களை புல்லட் பட்டியலாக பரிந்துரைக்கவும்"
            
            response = self.model.generate_content(
                prompt,
                generation_config={"temperature": 0.7}
            )
            return [line.strip('- ').strip() for line in response.text.split('\n') if line.strip()]
        except Exception as e:
            logger.error(f"Suggestion error for {query}: {str(e)}")
            return ["Meenakshi Temple", "Brihadeeswarar Temple", "Mahabalipuram Shore Temple"]

# Initialize the explorer
try:
    explorer = TNHeritageExplorer(gemini_key="AIzaSyAffTHn18BLwagEpJee5Nvaf_XHyHP255s")
except Exception as e:
    logger.critical(f"Failed to initialize TNHeritageExplorer: {str(e)}")
    raise

@app.route('/')
def home():
    return "Tamil Nadu Heritage Explorer API is running. Use /chat endpoint for queries"

@app.route('/health', methods=['GET'])
def health_check():
    return jsonify({"status": "healthy", "service": "Tamil Nadu Heritage Explorer"})

@app.route('/chat', methods=['POST'])
def chat():
    try:
        data = request.get_json()
        if not data:
            return jsonify({
                "type": "error",
                "response": {
                    "text": "No data provided",
                    "error": True
                }
            }), 400
        
        query = data.get('query')
        language = data.get('language', 'en')
        
        if not query:
            return jsonify({
                "type": "error",
                "response": {
                    "text": "Query parameter is required",
                    "error": True
                }
            }), 400
        
        logger.info(f"Processing query: {query} in language: {language}")
        result = explorer.get_heritage_info(query, language)
        
        # Ensure the response always has a 'text' field
        if result["type"] == "error":
            if isinstance(result["response"], str):
                result["response"] = {"text": result["response"], "error": True}
        else:
            if "text" not in result["response"]:
                # Convert the detailed response to a text summary
                result["response"]["text"] = _format_response_text(result["response"])
        
        return jsonify(result)
        
    except Exception as e:
        logger.error(f"Error in chat endpoint: {str(e)}")
        return jsonify({
            "type": "error",
            "response": {
                "text": f"Internal server error: {str(e)}",
                "error": True
            }
        }), 500

def _format_response_text(response_data):
    """Format the detailed response into a text summary"""
    text_parts = []
    
    if response_data.get("name"):
        text_parts.append(f"Name: {response_data['name']}")
    
    if response_data.get("description"):
        text_parts.append(f"\nDescription:\n{response_data['description']}")
    
    if response_data.get("historical_significance"):
        text_parts.append(f"\nHistorical Significance:\n{response_data['historical_significance']}")
    
    if response_data.get("unique_features"):
        features = response_data["unique_features"]
        if isinstance(features, list):
            text_parts.append("\nUnique Features:")
            text_parts.extend([f"- {feature}" for feature in features])
        else:
            text_parts.append(f"\nUnique Features:\n{features}")
    
    return "\n".join(text_parts)

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)